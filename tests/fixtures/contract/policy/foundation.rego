package main

import rego.v1

valid_project_types := {"lab", "enterprise", "platform", "module-catalog"}
deployment_profiles := {"lab", "enterprise", "platform"}
common_strings := {"program", "project_id", "owner"}
deployment_strings := {"environment", "cost_center"}

non_empty_string(val) if {
	is_string(val)
	count(trim_space(val)) > 0
}

deny contains "Metadata must be a JSON object" if {
	not is_object(input)
}

deny contains "Unsupported or missing schema_version (expected integer 2)" if {
	is_object(input)
	object.get(input, "schema_version", null) != 2
}

deny contains "Invalid or missing project_type" if {
	is_object(input)
	not input.project_type in valid_project_types
}

deny contains sprintf("Missing or invalid common string attribute: %s", [key]) if {
	is_object(input)
	some key in common_strings
	not non_empty_string(object.get(input, key, null))
}

deny contains "project_id must be lowercase kebab-case (3-64 chars)" if {
	is_object(input)
	pid := object.get(input, "project_id", null)
	non_empty_string(pid)
	not regex.match(`^[a-z0-9][a-z0-9-]{1,62}[a-z0-9]$`, pid)
}

deny contains "Only synthetic data is allowed" if {
	is_object(input)
	object.get(input, "data_classification", null) != "synthetic"
}

deny contains "lab_id is required for project_type 'lab'" if {
	is_object(input)
	input.project_type == "lab"
	not non_empty_string(object.get(input, "lab_id", null))
}

deny contains "lab_id is allowed only for project_type 'lab'" if {
	is_object(input)
	input.project_type in valid_project_types
	input.project_type != "lab"
	object.get(input, "lab_id", null) != null
}

deny contains sprintf("Missing or invalid deployment attribute: %s", [key]) if {
	is_object(input)
	input.project_type in deployment_profiles
	some key in deployment_strings
	not non_empty_string(object.get(input, key, null))
}

deny contains "Budget must be a positive number for deployment profiles" if {
	is_object(input)
	input.project_type in deployment_profiles
	b := object.get(input, "budget_usd", null)
	not is_number(b)
}

deny contains "Budget must be positive for deployment profiles" if {
	is_object(input)
	input.project_type in deployment_profiles
	b := object.get(input, "budget_usd", null)
	is_number(b)
	b <= 0
}

valid_single_region if {
	non_empty_string(object.get(input, "region", null))
	object.get(input, "regions", null) == null
}

valid_multi_regions if {
	regs := object.get(input, "regions", null)
	object.get(input, "region", null) == null
	is_array(regs)
	count(regs) > 0
	every r in regs {
		non_empty_string(r)
	}
	count({r | some r in regs}) == count(regs)
}

deny contains "Deployment profiles require exactly one of non-empty 'region' or unique non-empty 'regions' list" if {
	is_object(input)
	input.project_type in deployment_profiles
	not valid_single_region
	not valid_multi_regions
}
