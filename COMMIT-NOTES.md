# Committing changes to pa-fix

## One-liner (stage everything, commit, push)

    cd ~/Claude/global-protect && git add -A && git commit -m "Describe your change" && git push

Replace the message in quotes each time.

## Step by step

    cd ~/Claude/global-protect
    git status                      # see what changed
    git add -A                      # stage all changes (or: git add README.md)
    git commit -m "Describe your change"
    git push                        # upload to GitHub

## Notes
- Repo: https://github.com/ewood-hms/pa-fix (branch: main)
- If `git push` asks for a login, use username `ewood-hms` and a personal
  access token as the password (github.com/settings/tokens), or run `gh auth login` once.
- Pull changes made elsewhere first with `git pull`.
