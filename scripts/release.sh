#!/bin/bash
# Release script for Adaptive Tutor
# Usage: ./scripts/release.sh [version]

set -e

VERSION=${1:-"2.0.0"}
REPO_URL="https://github.com/BillChen-29/adaptive-tutor"

echo "🚀 Releasing Adaptive Tutor v${VERSION}"

# Check if on main branch
BRANCH=$(git branch --show-current)
if [ "$BRANCH" != "main" ]; then
    echo "❌ Not on main branch. Current: $BRANCH"
    echo "   Run: git checkout main"
    exit 1
fi

# Check for uncommitted changes
if [ -n "$(git status --porcelain)" ]; then
    echo "❌ Uncommitted changes found"
    git status --short
    exit 1
fi

# Update version in SKILL.md
echo "📝 Updating version in SKILL.md..."
sed -i '' "s/version: .*/version: ${VERSION}/" SKILL.md

# Commit version bump
git add SKILL.md
git commit -m "chore: bump version to ${VERSION}"

# Create tag
echo "🏷️  Creating tag v${VERSION}..."
git tag -a "v${VERSION}" -m "Release v${VERSION}"

# Push
echo "📤 Pushing to remote..."
git push origin main
git push origin "v${VERSION}"

echo ""
echo "✅ Release v${VERSION} created!"
echo ""
echo "📋 Next steps:"
echo "   1. Go to: ${REPO_URL}/releases/new"
echo "   2. Select tag: v${VERSION}"
echo "   3. Copy release notes from RELEASE_NOTES.md"
echo "   4. Publish release"
echo ""
echo "📦 Users can install with:"
echo "   hermes skill install adaptive-tutor"
echo "   # or"
echo "   git clone ${REPO_URL}.git ~/.hermes/skills/note-taking/adaptive-tutor"
