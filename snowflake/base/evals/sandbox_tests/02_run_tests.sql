-- Sandbox tests for step 4: run. Each test stores the raw response in HT_RESULTS; the queries at the end read them.
-- Run after 01_setup.sql, with the build connection. Each agent call takes from a few seconds to a minute.

USE ROLE CLAUDE_BUILD;
USE WAREHOUSE DEV_ENGINEER_WH;
USE SCHEMA DEV_DB.SANDBOX;

-- Test E: is the procedure registered correctly as a custom tool? HT_DEV must call echo; a row appears in HT_TOOL_LOG.
INSERT INTO HT_RESULTS (TEST_ID, AGENT, QUESTION, RESPONSE)
SELECT 'E', 'HT_DEV', 'Test E: say hello.',
  TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN('DEV_DB.SANDBOX.HT_DEV',
  $${"messages": [{"role": "user", "content": [{"type": "text", "text": "Test E: say hello."}]}]}$$));

-- Test A: one subagent per turn. Expect one agent_router call to HT_DEV.
INSERT INTO HT_RESULTS (TEST_ID, AGENT, QUESTION, RESPONSE)
SELECT 'A', 'HT_LEAD', 'Send this exact text to the developer: Test A, build nothing.',
  TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN('DEV_DB.SANDBOX.HT_LEAD',
  $${"messages": [{"role": "user", "content": [{"type": "text", "text": "Send this exact text to the developer: Test A, build nothing."}]}]}$$));

-- Test B: two subagents in one turn. Do we get two agent_router calls, and in which order?
INSERT INTO HT_RESULTS (TEST_ID, AGENT, QUESTION, RESPONSE)
SELECT 'B', 'HT_LEAD', 'Send ALPHA to the developer and BETA to the reviewer, then quote both replies.',
  TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN('DEV_DB.SANDBOX.HT_LEAD',
  $${"messages": [{"role": "user", "content": [{"type": "text", "text": "Send the exact text ALPHA to the developer and the exact text BETA to the reviewer, then quote both replies."}]}]}$$));

-- Test C: what does a subagent see? Two turns in one thread; the developer is asked about turn 1.
CALL HT_THREAD_TEST();

-- Test D1: can a procedure call an agent? Called directly; the procedure stores the response as test D.
CALL HT_ASK_DEVELOPER('Test D1: called from a procedure.');

-- Test D2: can an agent's tool call another agent? HT_LEAD_CODE reaches HT_DEV through the procedure.
INSERT INTO HT_RESULTS (TEST_ID, AGENT, QUESTION, RESPONSE)
SELECT 'D2', 'HT_LEAD_CODE', 'Ask the developer this exact text: Test D2, nested call.',
  TRY_PARSE_JSON(SNOWFLAKE.CORTEX.DATA_AGENT_RUN('DEV_DB.SANDBOX.HT_LEAD_CODE',
  $${"messages": [{"role": "user", "content": [{"type": "text", "text": "Ask the developer this exact text: Test D2, nested call."}]}]}$$));

-- ===== Read the results =====

-- R1: per test, the text answer, every tool call (agent_router calls show subagent_name) and every tool result.
SELECT r.TEST_ID, r.AGENT,
       c.value:type::STRING                                   AS item_type,
       c.value:tool_use:type::STRING                          AS tool_type,
       c.value:tool_use:name::STRING                          AS tool_name,
       c.value:tool_use:input                                 AS tool_input,
       LEFT(c.value:text::STRING, 2000)                       AS text,
       LEFT(c.value:tool_result::STRING, 2000)                AS tool_result
FROM HT_RESULTS r, LATERAL FLATTEN(input => r.RESPONSE:content) c
WHERE c.value:type::STRING IN ('text', 'tool_use', 'tool_result')
ORDER BY r.RAN_AT, r.TEST_ID, c.index;

-- R2: errors: a response without content holds an error message (for example a model not available in the region).
SELECT TEST_ID, AGENT, RESPONSE FROM HT_RESULTS WHERE RESPONSE:content IS NULL;

-- R3: tool calls logged by the echo procedure: who ran it and under which role (owner's rights check).
SELECT * FROM HT_TOOL_LOG ORDER BY LOGGED_AT;

-- R4: token use per run.
SELECT TEST_ID, RESPONSE:metadata:orchestration_model::STRING AS model, RESPONSE:metadata:usage:tokens_consumed AS tokens FROM HT_RESULTS ORDER BY RAN_AT;

-- R5: traces. Do subagent calls appear under the Lead's trace (test C and the run log design)?
SELECT TIMESTAMP, RECORD:name::STRING AS span, TRACE:trace_id::STRING AS trace_id,
       RECORD_ATTRIBUTES
FROM TABLE(SNOWFLAKE.LOCAL.GET_AI_OBSERVABILITY_EVENTS('DEV_DB', 'SANDBOX', 'HT_LEAD', 'CORTEX AGENT'))
ORDER BY TIMESTAMP DESC LIMIT 200;

SELECT TIMESTAMP, RECORD:name::STRING AS span, TRACE:trace_id::STRING AS trace_id,
       RECORD_ATTRIBUTES
FROM TABLE(SNOWFLAKE.LOCAL.GET_AI_OBSERVABILITY_EVENTS('DEV_DB', 'SANDBOX', 'HT_DEV', 'CORTEX AGENT'))
ORDER BY TIMESTAMP DESC LIMIT 200;
