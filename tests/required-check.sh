#!/bin/sh
# main only accepts a pull request once a status named "check" passes.
# Only check.yml reports it, so this fails if that file stops doing so.
file=.github/workflows/check.yml
cr=$(printf '\r')
trigger= job= renamed= section= key=

[ -r "$file" ] || { echo "FAIL: cannot read $file"; exit 1; }
while IFS= read -r line || [ -n "$line" ]; do
  line=${line%"$cr"}
  case $line in
    "on: ["*pull_request[],]*) trigger=yes ;;
    "jobs:") section=jobs key= ;;
    [!\ \#]*) section= key= ;;
    "  check:") [ "$section" = jobs ] && key=check job=yes ;;
    "  "[!\ \#]*) key= ;;
    "    name:"*) [ "$key" = check ] && renamed=yes ;;
  esac
done < "$file"

[ "$trigger" ] || { echo "FAIL: $file does not run on pull_request"; exit 1; }
[ "$job" ] || { echo "FAIL: $file has no job with the id check"; exit 1; }
[ -z "$renamed" ] || { echo "FAIL: the check job sets its own name"; exit 1; }
echo "PASS: $file reports check on pull requests"
