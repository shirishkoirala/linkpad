set positional-arguments

# Preview or delete branches already merged into origin/dev.
clean-branches *flags:
    @bash scripts/clean-merged-branches "$@"
