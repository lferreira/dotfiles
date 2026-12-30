# The stowed gitconfig rewrites GitHub HTTPS URLs to SSH.
# GitHub-hosted runners have no GitHub SSH key, so CI git commands ignore
# that global rewrite and keep clones on HTTPS.
export GIT_CONFIG_GLOBAL=/dev/null
