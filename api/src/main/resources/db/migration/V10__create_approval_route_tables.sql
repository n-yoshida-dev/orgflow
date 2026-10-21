CREATE TABLE approval_routes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid (),
  tenant_id uuid NOT NULL,
  name varchar(100) NOT NULL,
  CONSTRAINT fk_approval_routes_tenants FOREIGN KEY (tenant_id) REFERENCES tenants (id),
  CONSTRAINT unique_approval_routes_id_tenant UNIQUE (id, tenant_id),
  CONSTRAINT unique_approval_routes_tenant_name UNIQUE (tenant_id, name)
);

CREATE TABLE approval_route_steps (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid (),
  step_no integer NOT NULL,
  approval_route_id uuid NOT NULL,
  CONSTRAINT fk_approval_route_steps_approval_routes FOREIGN KEY (approval_route_id) REFERENCES approval_routes (id),
  CONSTRAINT unique_approval_route_steps_route_step_no UNIQUE (approval_route_id, step_no)
);

CREATE TABLE approval_route_step_approvers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid (),
  user_id uuid NOT NULL,
  approval_route_step_id uuid NOT NULL,
  CONSTRAINT fk_approval_route_step_approvers_users FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT fk_approval_route_step_approvers_approval_route_steps FOREIGN KEY (approval_route_step_id) REFERENCES approval_route_steps (id),
  CONSTRAINT unique_approval_route_step_approvers_user_step UNIQUE (user_id, approval_route_step_id)
);

CREATE TABLE approval_policies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid (),
  tenant_id uuid NOT NULL,
  policy_name varchar(100) NOT NULL,
  internal_organization_id uuid NOT NULL,
  request_type text NOT NULL,
  min_amount integer NOT NULL,
  approval_route_id uuid NOT NULL,
  CONSTRAINT fk_approval_policies_tenants FOREIGN KEY (tenant_id) REFERENCES tenants (id),
  CONSTRAINT fk_approval_policies_internal_organizations FOREIGN KEY (internal_organization_id, tenant_id) REFERENCES internal_organizations (id, tenant_id),
  CONSTRAINT fk_approval_policies_approval_routes FOREIGN KEY (approval_route_id, tenant_id) REFERENCES approval_routes (id, tenant_id),
  CONSTRAINT check_approval_policies_request_type CHECK (
    request_type IN (
      'transportation_expenses',
      'travel_expenses',
      'equipment_purchase_expenses'
    )
  ),
  CONSTRAINT unique_approval_policies_tenant_policy_name UNIQUE (tenant_id, policy_name),
  CONSTRAINT unique_approval_policies_tenant_org_type_min_amount UNIQUE (
    tenant_id,
    internal_organization_id,
    request_type,
    min_amount
  )
);

-- ここから下に、写しの 3 つ（applied_approval_routes・applied_approval_route_steps・applied_approval_route_step_approvers）を書く
CREATE TABLE applied_approval_routes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid (),
  request_id uuid NOT NULL UNIQUE,
  approval_policy_id uuid NOT NULL,
  CONSTRAINT fk_applied_approval_routes_request_id FOREIGN KEY (request_id) REFERENCES requests (id),
  CONSTRAINT fk_applied_approval_routes_approval_policy_id FOREIGN KEY (approval_policy_id) REFERENCES approval_policies (id),
  CONSTRAINT unique_applied_approval_routes_request_id UNIQUE (id, request_id)
);

CREATE TABLE applied_approval_route_steps (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid (),
  step_no integer NOT NULL,
  applied_approval_route_id uuid NOT NULL,
  request_id uuid NOT NULL,
  CONSTRAINT fk_applied_approval_route_steps_request_id FOREIGN KEY (request_id) REFERENCES requests (id),
  CONSTRAINT unique_applied_approval_route_steps_request_id UNIQUE (request_id, id),
  CONSTRAINT unique_applied_approval_route_steps_step_no UNIQUE (applied_approval_route_id, step_no),
  CONSTRAINT fk_aars_request_id FOREIGN KEY (applied_approval_route_id, request_id) REFERENCES applied_approval_routes (id, request_id)
);

ALTER TABLE requests ADD CONSTRAINT fk_requests_id_current_applied_approval_route_step_id FOREIGN KEY (id, current_applied_approval_route_step_id) REFERENCES applied_approval_route_steps (request_id, id);

CREATE TABLE applied_approval_route_step_approvers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid (),
  user_id uuid NOT NULL,
  applied_approval_route_step_id uuid NOT NULL,
  CONSTRAINT fk_applied_approval_route_step_approvers_user_id FOREIGN KEY (user_id) REFERENCES users (id),
  CONSTRAINT fk_aarsa_steps FOREIGN KEY (applied_approval_route_step_id) REFERENCES applied_approval_route_steps (id),
  CONSTRAINT unique_aarsa_steps UNIQUE (user_id, applied_approval_route_step_id)
);