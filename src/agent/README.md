# src/agent: starting agents and reading their output

`agent.blood` holds what is shared, and each agent has one small file that turns its output into the same `Event`s.
Open only the agent you are changing.

| To change | Look at |
|---|---|
| What an agent can report | `Event` in `agent.blood` |
| Which agents and effort levels exist | `Kind`, `Kind.efforts` |
| Handling one line of output | `Link.read`, then `parse` in that agent's file |
| The JSON-RPC talk with Codex and Antigravity | `Link.hello`, `Link.begin`, `Link.request`, `Link.answered` |
| Program arguments | `start` in that agent's file. The shared `start` in `agent.blood` picks one. |
| What a message to the agent looks like | `message` in that agent's file, sent by `Link.send` |
| Stopping a reply | `Link.interrupt` |
| Sending into a running reply, and answering a question | `Link.send`, `Link.answer`; each agent's own `questions` and `answer`, `steer` for Codex |
| Usage limits and context size | Claude `rate_limits`, `result_events`; Codex `rate_limits`, `token_usage`; Antigravity `parse_usage`, `parse` |
| The `start_chat` tool agents can use | `tools.blood` |
| Reading JSON safely | `at`, `text_at`, `u64_at`, `items`, `is_true` in `agent.blood` |

Namespaces are `fleet.agent`, `fleet.claude`, `fleet.codex`, `fleet.antigravity` and `fleet.tools`, for example `blood show fleet.codex.parse`.

**A new event takes:** a case in `Event`, the `parse` of each agent that sends it, an arm in `apply` in `src/app/main.blood`,
the stand-in in `src/fake/main.blood`, and a real sample line in the tests.

**Sample output is already in `*_tests.blood` and `src/fake`.** Check there before recording an agent again. When you do record,
save it to a file in `build\` and print only the lines you need: full schemas and logs run to tens of thousands of tokens.
