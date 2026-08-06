param (
  [string]$version
)

$ErrorActionPreference = "Stop"

Write-Host "🔄 Updating Cargo.toml to version $version"

(Get-Content Cargo.toml) `
  -replace '^version = ".*"', "version = `"$version`"" |
  Set-Content Cargo.toml

Write-Host "✅ Updated Cargo.toml:"
Select-String '^version =' Cargo.toml

Write-Host "🔄 Syncing Cargo.lock to version $version"
cargo update -p EdenExplorer --precise $version

git config user.name "github-actions"
git config user.email "github-actions@github.com"

git add Cargo.toml Cargo.lock

if (git diff --cached --quiet) {
  Write-Host "No changes to commit"
} else {
  git commit -m "chore(release): $version [skip ci]"
  git push origin HEAD:main
}