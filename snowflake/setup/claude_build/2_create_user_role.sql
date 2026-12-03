-- Step 2: service user and role for Claude's build connection. Run in Snowsight as ACCOUNTADMIN.
-- Made outside DCM for now (see README). Only what the sandbox tests need; more is granted later, after review.

-- Role (USERADMIN creates roles; SYSADMIN gets it in the hierarchy, like CLAUDE_READ)
USE ROLE USERADMIN;
CREATE ROLE IF NOT EXISTS CLAUDE_BUILD COMMENT = 'Claude build access: runs reviewed scripts; temporary, outside DCM';
GRANT ROLE CLAUDE_BUILD TO ROLE SYSADMIN;

-- Service user with key-pair authentication (public key only; Claude fills it in from claude_build_public.txt)
CREATE USER IF NOT EXISTS CLAUDE_BUILD_SRV
  TYPE = SERVICE
  DEFAULT_ROLE = CLAUDE_BUILD
  DEFAULT_WAREHOUSE = DEV_ENGINEER_WH
  RSA_PUBLIC_KEY = '<<CLAUDE_BUILD_PUBLIC_KEY>>'
  COMMENT = 'Claude build connection (snowflake-build)';
GRANT ROLE CLAUDE_BUILD TO USER CLAUDE_BUILD_SRV;

-- Grants on DCM-owned objects (SECURITYADMIN has MANAGE GRANTS)
USE ROLE SECURITYADMIN;
GRANT USAGE ON WAREHOUSE DEV_ENGINEER_WH TO ROLE CLAUDE_BUILD;
GRANT USAGE ON DATABASE DEV_DB TO ROLE CLAUDE_BUILD;
GRANT DATABASE ROLE DEV_DB.SANDBOX_FULL TO ROLE CLAUDE_BUILD;   -- tables, views, procedures, functions, stages ... in SANDBOX
GRANT CREATE AGENT ON SCHEMA DEV_DB.SANDBOX TO ROLE CLAUDE_BUILD; -- not in SANDBOX_FULL; needed for the agent tests

-- Cortex: use models and agents (by default also granted to PUBLIC; explicit here so it does not depend on that)
USE ROLE ACCOUNTADMIN;
GRANT DATABASE ROLE SNOWFLAKE.CORTEX_USER TO ROLE CLAUDE_BUILD;

-- Check
SHOW GRANTS TO ROLE CLAUDE_BUILD;
SHOW GRANTS TO USER CLAUDE_BUILD_SRV;
