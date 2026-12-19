# RTL9617C local patches

Base https://github.com/crysister/rtl9617c-immortalwrt.git master at 83001fb01da2de1172306b55aa42953a5bf532c1.
Copy this directory outside the checkout. From a clean disposable checkout at that commit, set P to the absolute directory containing series and run

```sh
set -eu
while IFS= read -r file; do
    git apply --index --whitespace=nowarn "$P/$file"
done < "$P/series"
test "$(git write-tree)" = 930fdc11b33ec2061e47a9f9812049874a597b7f
```

The expected tree excludes this export directory. The integration branch already contains the changes.
For updates, replay on the full new upstream tip, resolve and retest each layer, then regenerate each patch with git diff --binary --full-index --no-renames between consecutive commits. Refresh the base and expected tree.
