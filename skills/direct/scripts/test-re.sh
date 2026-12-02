not_lint_sh='(l|li|lin|lint|([^l/]|l[^i/]|li[^n/]|lin[^t/]|lint[^-/])[^/]*|lint-(h|sh|[^/]*([^h/]|[^s/]h|[^./]sh))?|[^/]*-test\.sh)?'
test_re="(^|/)(tests?|tests_unit|__tests__|fixtures?)/(.*/)?$not_lint_sh\$|"'(^|/)test_[^/]*\.py$|_test\.py$|(^|/)conftest\.py$|\.(test|spec)\.[cm]?[jt]sx?$'
