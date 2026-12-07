#!/bin/sh
# Run in gitlab-rails after fork.patch. The patch is made against the 19.7 sources, and three hunks
# of the diff-hiding change have a context that older releases (19.5) do not have. The expected
# rejects are replaced here by the same one-line insertions. Any other reject fails the build.
set -eu

expected="app/models/merge_request_diff.rb.rej lib/gitlab/git/diff.rb.rej lib/gitlab/git/diff_collection.rb.rej app/controllers/search_controller.rb.rej app/services/merge_requests/post_merge_service.rb.rej"

for rej in $(find . -name '*.rej' | sed 's|^\./||'); do
  case " $expected " in
    *" $rej "*) ;;
    *) echo "unexpected reject: $rej" >&2; exit 1 ;;
  esac
done

if [ -e app/models/merge_request_diff.rb.rej ]; then
  sed -i '/options\[:generated_files\] = compare\.generated_files/a\      options[:ui_ignore] = ui_ignore' app/models/merge_request_diff.rb
fi
if [ -e lib/gitlab/git/diff.rb.rej ]; then
  sed -i 's/:generated_files, :offset_index\]/:generated_files, :offset_index, :ui_ignore]/' lib/gitlab/git/diff.rb
fi
if [ -e lib/gitlab/git/diff_collection.rb.rej ]; then
  sed -i '/@generated_files = options\.fetch(:generated_files, nil)/a\        @ui_ignore = options.fetch(:ui_ignore, nil)\n        @ui_ignore = nil if @ui_ignore\&.empty?' lib/gitlab/git/diff_collection.rb
fi
if [ -e app/services/merge_requests/post_merge_service.rb.rej ]; then
  sed -i '/return unless issue\.autoclose_by_merged_closing_merge_request?/i\        return if ::Sprints::SetStatusService.new(issue, current_user).execute(::Gitlab::Sprint::DONE)\n' app/services/merge_requests/post_merge_service.rb
fi
# Search counts and autocomplete: no max-age, so a reload revalidates them (19.5 has the old comments).
sed -i -e '/# Users switching tabs will keep fetching/,/^    expires_in 1.minute$/d' \
  -e '/# Cache the response on the frontend/{N;/expires_in 1.minute/d}' app/controllers/search_controller.rb
find . -name '*.rej' -delete

grep -q 'options\[:ui_ignore\] = ui_ignore' app/models/merge_request_diff.rb
! grep -q 'expires_in 1.minute' app/controllers/search_controller.rb
grep -q ':offset_index.*:ui_ignore\|^ *:ui_ignore\]' lib/gitlab/git/diff.rb
grep -q '@ui_ignore = options.fetch(:ui_ignore, nil)' lib/gitlab/git/diff_collection.rb
grep -q 'Sprints::SetStatusService' app/services/merge_requests/post_merge_service.rb
echo "compat ok"
