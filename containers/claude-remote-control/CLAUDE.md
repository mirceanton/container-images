# Shared workspace

- Multiple sessions share this workspace and its credentials.
- Before editing a repository concurrently, use a separate Git worktree for each
  session and verify its path and branch. Never switch branches in another
  session's checkout.
- Do not merge a pull request unless the user explicitly requests or approves
  the merge. Respect the repository's CI and branch protection rules.
- Do not assume Kubernetes credentials, production secrets, or container
  build privileges are available.
