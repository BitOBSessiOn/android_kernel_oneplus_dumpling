# The kernel and its in-tree drivers are built by LineageOS kernel build rules.
# Stop Android.mk discovery here so vendor driver makefiles are not registered
# as standalone Android modules alongside the platform's header libraries.
