# SELinux-aware progams write to entries here
SANDBOX_WRITE="${SANDBOX_WRITE}:/sys/fs/selinux/"

# for setfscreatecon
SANDBOX_WRITE="${SANDBOX_WRITE}:/proc/self/"
