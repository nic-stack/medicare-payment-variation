select state as geography_id, state_name, region from {{ ref('states') }}
