const input = $input.first()?.json || {};
throw new Error("SYNTHETIC_CHILD_EXECUTION_FAILURE:" + String(input.case_id || "NO_CASE"));
