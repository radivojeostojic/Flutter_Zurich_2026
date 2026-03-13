#!/bin/bash
# check_architecture.sh — 20 lines of bash that enforce the dependency rule.
#
# From the talk (Slide 43):
#   "grep, a for loop, and a non-zero exit code. Runs in CI on every PR.
#    Violation found, pipeline fails, PR can't merge.
#    Twenty lines of bash. More valuable than any architecture decision record."

set -e
VIOLATIONS=0

# Rule 1: No feature imports another feature
for pkg in packages/feature_*; do
  PKG_NAME=$(basename "$pkg")
  for other in packages/feature_*; do
    OTHER_NAME=$(basename "$other")
    [ "$PKG_NAME" = "$OTHER_NAME" ] && continue
    if grep -r "import 'package:$OTHER_NAME/" "$pkg/lib" 2>/dev/null; then
      echo "VIOLATION: $PKG_NAME imports from $OTHER_NAME"
      VIOLATIONS=$((VIOLATIONS + 1))
    fi
  done
done

# Rule 2: No feature imports package:http directly (use core_network)
for pkg in packages/feature_*; do
  if grep -r "import 'package:http/" "$pkg/lib" 2>/dev/null; then
    echo "VIOLATION: $(basename "$pkg") imports package:http directly"
    VIOLATIONS=$((VIOLATIONS + 1))
  fi
done

# Rule 3: Core packages don't import features
for pkg in packages/core_* packages/shared_*; do
  if grep -r "import 'package:feature_" "$pkg/lib" 2>/dev/null; then
    echo "VIOLATION: $(basename "$pkg") imports a feature package"
    VIOLATIONS=$((VIOLATIONS + 1))
  fi
done

if [ $VIOLATIONS -gt 0 ]; then
  echo ""
  echo "Found $VIOLATIONS architecture violation(s). Fix before merging."
  exit 1
fi

echo "Architecture check passed."
