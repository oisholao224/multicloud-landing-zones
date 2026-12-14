#!/usr/bin/env bash
# Initialise an environment's backend from its values.yaml (backend blocks can't use variables).
#   scripts/init-backend.sh aws/envs/prod
set -euo pipefail
dir="${1:?usage: init-backend.sh <cloud>/envs/<env>}"
cloud="${dir%%/*}"

args=$(python3 - "$dir/values.yaml" "$cloud" <<'PY'
import sys, yaml
v, cloud = yaml.safe_load(open(sys.argv[1])), sys.argv[2]
s = v["state"]
cfg = {
    "aws":   {"bucket": s["bucket"], "key": s["key"], "region": v["region"], "dynamodb_table": s["lock_table"], "encrypt": "true"},
    "azure": {"resource_group_name": s["resource_group_name"], "storage_account_name": s["storage_account_name"],
              "container_name": s["container_name"], "key": s["key"], "use_azuread_auth": "true"},
    "oci":   {"bucket": s["bucket"], "key": s["key"], "region": v["region"],
              "endpoints": "{s3=\"https://%s.compat.objectstorage.%s.oraclecloud.com\"}" % (s["namespace"], v["region"]),
              "skip_region_validation": "true", "skip_credentials_validation": "true",
              "skip_requesting_account_id": "true", "skip_s3_checksum": "true", "use_path_style": "true"},
}[cloud]
print(" ".join(f"-backend-config={k}={val}" for k, val in cfg.items()))
PY
)
# shellcheck disable=SC2086
terraform -chdir="$dir" init $args
