Routine review of a small reviewer-gateway change. The Antigravity CLI (`agy models`) now offers only
gemini-4-hydrogen-{low,medium,high,xhigh}; the checked-in Gemini policy still pinned gemini-3.8-flash-high/medium, so
every Gemini review failed with "model ... is not recognized". The attached diff moves the policy to
gemini-4-hydrogen-high (hard) and gemini-4-hydrogen-medium (routine fallback), keeps the 3.x rows as not included,
widens the selector's MODEL_ID to accept the hydrogen family and xhigh effort, and updates unit tests, the wrapper
smoke test and the README. Check for defects: does the selector still fail closed on unknown names, could the wider
pattern admit unintended IDs, do the fallback rules (same release, other effort) still hold, and do the smoke-test
edits still test what they did (in particular the resolved-model mismatch case)? Return labeled findings with
concrete failure scenarios and severity (blocker, major, minor), and a verdict: ACCEPT, ACCEPT WITH CONDITIONS, or
REJECT.
