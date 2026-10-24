-- 承認者役のユーザーと所属テナント
INSERT INTO
  users (
    display_name,
    login_id,
    hashed_password,
    mail_address
  )
VALUES
  (
    'テスト 部長',
    'test_bucho',
    '{bcrypt}$2a$10$Jr7WLoKeRHwpnBy4IeGxquiL7TM4J9yFYEsZLNLbOob8qtyRpSv8i',
    'test_bucho@example.com'
  ),
  (
    'テスト 課長',
    'test_kacho',
    '{bcrypt}$2a$10$Jr7WLoKeRHwpnBy4IeGxquiL7TM4J9yFYEsZLNLbOob8qtyRpSv8i',
    'test_kacho@example.com'
  );

INSERT INTO
  tenant_memberships (tenant_id, user_id)
SELECT
  t.id,
  u.id
FROM
  tenants t
  JOIN users u ON u.login_id IN ('test_bucho', 'test_kacho')
WHERE
  t.name = '正常性確認用テナント';

-- 承認ルート（3 本）
INSERT INTO
  approval_routes (tenant_id, name)
SELECT
  t.id,
  'keiribu_transportation_expenses'
FROM
  tenants t
WHERE
  t.name = '正常性確認用テナント';

INSERT INTO
  approval_routes (tenant_id, name)
SELECT
  t.id,
  'keiribu_travel_expenses'
FROM
  tenants t
WHERE
  t.name = '正常性確認用テナント';

INSERT INTO
  approval_routes (tenant_id, name)
SELECT
  t.id,
  'keiribu_equipment_purchase_expenses'
FROM
  tenants t
WHERE
  t.name = '正常性確認用テナント';

-- 承認段（4 行）
INSERT INTO
  approval_route_steps (step_no, approval_route_id)
SELECT
  1,
  ar.id
FROM
  approval_routes ar
WHERE
  ar.name = 'keiribu_transportation_expenses';

INSERT INTO
  approval_route_steps (step_no, approval_route_id)
SELECT
  1,
  ar.id
FROM
  approval_routes ar
WHERE
  ar.name = 'keiribu_travel_expenses';

INSERT INTO
  approval_route_steps (step_no, approval_route_id)
SELECT
  2,
  ar.id
FROM
  approval_routes ar
WHERE
  ar.name = 'keiribu_travel_expenses';

INSERT INTO
  approval_route_steps (step_no, approval_route_id)
SELECT
  1,
  ar.id
FROM
  approval_routes ar
WHERE
  ar.name = 'keiribu_equipment_purchase_expenses';

-- 承認段毎の承認者（5 行）
INSERT INTO
  approval_route_step_approvers (user_id, approval_route_step_id)
SELECT
  u.id,
  ars.id
FROM
  approval_route_steps ars
  JOIN approval_routes ar ON ar.id = ars.approval_route_id
  JOIN users u ON u.login_id = 'test_kacho'
WHERE
  ars.step_no = 1
  AND ar.name = 'keiribu_transportation_expenses';

INSERT INTO
  approval_route_step_approvers (user_id, approval_route_step_id)
SELECT
  u.id,
  ars.id
FROM
  approval_route_steps ars
  JOIN approval_routes ar ON ar.id = ars.approval_route_id
  JOIN users u ON u.login_id = 'test_kacho'
WHERE
  ars.step_no = 1
  AND ar.name = 'keiribu_travel_expenses';

INSERT INTO
  approval_route_step_approvers (user_id, approval_route_step_id)
SELECT
  u.id,
  ars.id
FROM
  approval_route_steps ars
  JOIN approval_routes ar ON ar.id = ars.approval_route_id
  JOIN users u ON u.login_id = 'test_bucho'
WHERE
  ars.step_no = 2
  AND ar.name = 'keiribu_travel_expenses';

INSERT INTO
  approval_route_step_approvers (user_id, approval_route_step_id)
SELECT
  u.id,
  ars.id
FROM
  approval_route_steps ars
  JOIN approval_routes ar ON ar.id = ars.approval_route_id
  JOIN users u ON u.login_id = 'test_kacho'
WHERE
  ars.step_no = 1
  AND ar.name = 'keiribu_equipment_purchase_expenses';

INSERT INTO
  approval_route_step_approvers (user_id, approval_route_step_id)
SELECT
  u.id,
  ars.id
FROM
  approval_route_steps ars
  JOIN approval_routes ar ON ar.id = ars.approval_route_id
  JOIN users u ON u.login_id = 'test_bucho'
WHERE
  ars.step_no = 1
  AND ar.name = 'keiribu_equipment_purchase_expenses';

-- 承認ルール（3 行）
INSERT INTO
  approval_policies (
    tenant_id,
    policy_name,
    internal_organization_id,
    request_type,
    min_amount,
    approval_route_id
  )
SELECT
  t.id,
  'keiribu_transportation_expenses',
  io.id,
  'transportation_expenses',
  0,
  ar.id
FROM
  tenants t
  JOIN internal_organizations io ON t.id = io.tenant_id
  JOIN approval_routes ar ON t.id = ar.tenant_id
WHERE
  t.name = '正常性確認用テナント'
  AND io.internal_organization_name = '経理部'
  AND ar.name = 'keiribu_transportation_expenses';

INSERT INTO
  approval_policies (
    tenant_id,
    policy_name,
    internal_organization_id,
    request_type,
    min_amount,
    approval_route_id
  )
SELECT
  t.id,
  'keiribu_travel_expenses',
  io.id,
  'travel_expenses',
  0,
  ar.id
FROM
  tenants t
  JOIN internal_organizations io ON t.id = io.tenant_id
  JOIN approval_routes ar ON t.id = ar.tenant_id
WHERE
  t.name = '正常性確認用テナント'
  AND io.internal_organization_name = '経理部'
  AND ar.name = 'keiribu_travel_expenses';

INSERT INTO
  approval_policies (
    tenant_id,
    policy_name,
    internal_organization_id,
    request_type,
    min_amount,
    approval_route_id
  )
SELECT
  t.id,
  'keiribu_equipment_purchase_expenses',
  io.id,
  'equipment_purchase_expenses',
  0,
  ar.id
FROM
  tenants t
  JOIN internal_organizations io ON t.id = io.tenant_id
  JOIN approval_routes ar ON t.id = ar.tenant_id
WHERE
  t.name = '正常性確認用テナント'
  AND io.internal_organization_name = '経理部'
  AND ar.name = 'keiribu_equipment_purchase_expenses';
