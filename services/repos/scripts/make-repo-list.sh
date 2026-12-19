#!/usr/bin/env bash

set -euo pipefail

repo_list=$(gh repo list --limit 999 --source --visibility public --json name,isArchived)

write_repos() {
    for repo in $(jq -r ".[] | select(.isArchived == $1) | .name" <<< "$repo_list" | sort -f); do
        cat >> repos.cgitrc <<EOS
repo.url=${repo}
repo.path=/src/${repo}.git
repo.name=${repo}
repo.desc=${repo}
repo.owner=nsfisis
repo.homepage=https://github.com/nsfisis/${repo}

EOS
    done
}

cat < /dev/null > repos.cgitrc
write_repos false
echo "section=Archived" >> repos.cgitrc
echo >> repos.cgitrc
write_repos true
