CURRENT_BRANCH="$(git branch --show-current)"
SHORT_COMMIT="$(git rev-parse --short HEAD)"
TAG=$1

# Promotes the [Unreleased] section of CHANGELOG.md to [$TAG - today],
# starts a fresh [Unreleased] section, adds the compare link, then commits
# and pushes so the tag contains the changelog update.
update_changelog() {
  local changelog="CHANGELOG.md"
  local version="${TAG#v}"
  local today
  today="$(date +%Y-%m-%d)"

  if [[ ! -f "$changelog" ]]; then
    echo "[WARN] $changelog not found, skipping changelog update"
    return 0
  fi

  if ! grep -q '^## \[Unreleased\]$' "$changelog"; then
    echo '[WARN] No [Unreleased] section in CHANGELOG.md, skipping changelog update'
    return 0
  fi

  if [[ -z "$(awk '/^## \[Unreleased\]$/{f=1;next} /^## /{f=0} f && NF' "$changelog")" ]]; then
    echo '[WARN] [Unreleased] section is empty, skipping changelog update'
    return 0
  fi

  local prev_tag
  prev_tag="$(git describe --tags --abbrev=0 2>/dev/null || true)"

  local base
  base="$(sed -nE 's#^\[[^]]+\]: (https?://.*)/compare/.*$#\1#p' "$changelog" | head -1)"
  if [[ -z "$base" ]]; then
    base="$(git remote get-url origin | sed -E 's#^git@([^:]+):(.*)\.git$#https://\1/\2#')"
  fi

  local link_url
  if [[ -n "$prev_tag" ]]; then
    link_url="$base/compare/$prev_tag...$TAG"
  else
    link_url="$base/releases/tag/$TAG"
  fi

  awk -v ver="$version" -v today="$today" -v link="[$version]: $link_url" '
    !done && /^## \[Unreleased\]$/ {
      print "## [Unreleased]"
      print ""
      print "## [" ver "] - " today
      done = 1
      next
    }
    /^\[Unreleased\]:/ { print link; links = 1; next }
    !links && /^\[[^]]+\]:/ { print link; links = 1 }
    { print }
  ' "$changelog" > "$changelog.tmp" && mv "$changelog.tmp" "$changelog"

  if ! git commit -m "Changelog for $TAG" -- "$changelog"; then
    echo '[ERROR] Could not commit changelog update, aborting'
    exit 1
  fi

  if ! git push origin main; then
    echo '[ERROR] Could not push changelog update to main, aborting'
    exit 1
  fi
}

if ! command -v gh &> /dev/null; then
  echo "Github CLI is not installed!"
  echo "Please install: https://github.com/cli/cli";
  exit 1;
fi

gh auth status >/dev/null 2>&1 || gh auth login

if [[ "$CURRENT_BRANCH" != "main" ]]; then
  echo '[ERROR] You are not on main branch, aborting';
  exit 1;
fi

git fetch origin --tags --quiet

# check if origin/main is ahead of local main
git merge-base --is-ancestor origin/main HEAD || {
  echo '[WARN] Local main is behind origin/main. These are the commits:';
  echo
  git rev-list HEAD~1...origin/main --pretty=format:'  %Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%an, %cr)%Creset' --no-commit-header
  echo
  read -r -p "Do you want to continue? [y/N] " response
  case "$response" in
    [yY][eE][sS]|[yY])
      ;;
    *)
      exit 1
      ;;
  esac
}

echo ""
echo "Updating changelog for $TAG ..."
echo ""
update_changelog

echo ""
echo "Creating tag: $TAG"
echo ""
git tag $TAG
git push origin $TAG

echo ""
echo "Generating release ..."
gh release create $TAG --generate-notes --verify-tag
