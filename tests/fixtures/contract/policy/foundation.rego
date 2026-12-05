package main

import rego.v1

required := {"program", "environment", "data_classification", "owner", "cost_center", "lab_id", "region"}

deny contains sprintf("Missing required metadata: %s", [key]) if {
    some key in required
    not input[key]
}

deny contains "Only synthetic data is allowed" if {
    input.data_classification != "synthetic"
}

deny contains "Budget must be a positive number" if {
    not is_number(input.budget_usd)
}

deny contains "Budget must be positive" if {
    is_number(input.budget_usd)
    input.budget_usd <= 0
}
