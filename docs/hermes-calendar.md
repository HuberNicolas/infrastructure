# Calendar for Hermes

Hermes turns a message, a screenshot or a forwarded mail in Telegram into a calendar entry, adds a travel block by
public transport if needed, and reads the calendar to find free time. It works with any CalDAV server. The examples
use Infomaniak.

## Tools and rights

| Part | Version | Can | Cannot |
|---|---|---|---|
| [`@ni-c/caldav-mcp`](https://www.npmjs.com/package/@ni-c/caldav-mcp), MCP server in the image, `essential` set | 0.2.2 | Read: `list_calendars`, `list_events`, `get_event`, `search_events`, `get_free_busy`. Write: `create_event`, `update_event` | Delete or move to another calendar: there is no tool for it |
| [`oev`](../images/hermes-agent/bin/oev), own script | in the repository | Look up connections at `transport.opendata.ch` | Buy tickets |
| Skill [`kalender`](../images/hermes-agent/skills/kalender/SKILL.md) | in the repository | Describes the workflow: propose, wait for a yes, write (German) | Enforce anything, it is an instruction to the model |

`update_event` can change any field of an event, including its time.

These limits hold for the MCP server only. Hermes also has a shell and can read the password, see
[what remains](hermes-agent.md#what-remains).

## Setup

1. **App password:** create one at your provider, only for Hermes, so that you can revoke it alone. Never use a mail
   password or the account password.
2. **Credentials** into `/opt/data/.env` (mode 600). The command asks for them, the password stays hidden:

   ```bash
   ssh -t root@<server-ip> 'docker exec -it -u hermes $(docker ps -qf name=^hermes-) bash -c '\''
     sed -i "/^CALDAV_/d" /opt/data/.env
     read -rp "CalDAV URL: " u; read -rp "User: " n; read -rsp "App password: " p
     printf "CALDAV_URL=%s\nCALDAV_USERNAME=%s\nCALDAV_PASSWORD=\047%s\047\n" "$u" "$n" "$p" >> /opt/data/.env
     chmod 600 /opt/data/.env'\'''
   ```

   For Infomaniak the URL is `https://sync.infomaniak.com` and the user is the ID in capitals (e.g. `AB12345`), not
   the mail address. A password that contains `'` does not work with this command.
3. **MCP server** into `/opt/data/config.yaml`, unchanged (the `${…}` values come from `.env`):

   ```yaml
   mcp_servers:
     caldav:
       command: caldav-mcp
       trust: untrusted          # every write needs an approval in Telegram
       env:
         CALDAV_URL: ${CALDAV_URL}            # e.g. https://sync.infomaniak.com
         CALDAV_USERNAME: ${CALDAV_USERNAME}  # Infomaniak: the ID in capitals, e.g. AB12345
         CALDAV_PASSWORD: ${CALDAV_PASSWORD}  # app password, only for Hermes
         CALDAV_TIMEZONE: Europe/Zurich
         CALDAV_ALLOW_TOOLS: essential
   ```

   Only HTTPS: without `CALDAV_ALLOW_PLAINTEXT` the server refuses a plain `http` URL to another host.
4. **Skill** into the volume, from a clone of this repository:

   ```bash
   tar -C images/hermes-agent/skills -c kalender \
     | ssh root@<server-ip> 'docker exec -i -u hermes $(docker ps -qf name=^hermes-) tar -x --no-same-owner -C /opt/data/skills'
   ```

5. **`SOUL.md`:** append the section from [`SOUL.kalender.md`](../images/hermes-agent/skills/kalender/SOUL.kalender.md)
   to `/opt/data/SOUL.md` and fill in the placeholders there: start station, buffer, travel pass and calendar names.
   These values stay in the volume, never in the repository.
6. **Restart** the resource in Coolify.

## Test

1. Check that the server starts and offers 7 tools, none of them `delete_event`:

   ```bash
   ssh root@<server-ip> 'docker exec $(docker ps -qf name=^hermes-) hermes mcp test caldav'
   ```

   This does **not** check the login: it also succeeds without a password.
2. In Telegram, ask "Welche Kalender siehst du?". The answer must name your calendars. This checks URL and login.
3. Ask for a test event. Hermes proposes it; answer "ja". An approval request of the server `caldav` must appear.
   Deny it: nothing is written. Repeat and approve: the event shows up on your phone.

## Approvals: `trust: untrusted`

With `trust: untrusted`, Hermes asks before every call of a tool that the MCP server does not mark as read only, here
`create_event` and `update_event`. Reading needs no approval. **Without the line the tier is `full` and nothing asks.**
The read-only mark comes from the MCP server itself, one more reason to pin its version.

Tested with Hermes v0.21.6, `caldav-mcp` 0.2.2 and a local Radicale server; the answer to the request was simulated in
place of the Telegram button:

| Case | Result |
|---|---|
| `approvals.mode` `smart`, `manual` or `off` | Asks every time. `off` does **not** switch this gate off |
| YOLO mode (session or `HERMES_YOLO_MODE`) | Still asks |
| Answer "once", "session" or "always" | Allows this one call; the next call asks again. "Always" adds nothing to `command_allowlist` |
| Answer "deny" | Nothing is written |
| Cron job, also with `approvals.mode: off` and `cron_mode: approve` | Denied without asking: scheduled jobs cannot write |
| No `trust` line | Writes without asking |

Read in the code only, not tested: Telegram shows buttons for "session" and "always" although they act like "once"; a
request that nobody answers counts as not approved; `trust` is read when the MCP server is discovered, so restart
after changing it.

## Change the provider

Run step 2 of the setup with the new URL, user and app password, adjust the calendar names in `SOUL.md`, restart and
repeat the test. `config.yaml` and the skill stay. Then revoke the old app password.

## Update

Dependabot does not track npm globals. Check `npm view @ni-c/caldav-mcp version`, raise `CALDAV_MCP_VERSION` in the
[Dockerfile](../images/hermes-agent/Dockerfile), and check the tool list again (test step 1).

## Limits

- **Not tested yet:** a real provider (Infomaniak), the Telegram buttons, and the whole workflow with the model.
- **A travel block is a snapshot.** Delays and timetable changes do not update it.
- **No tickets**, at most a link to sbb.ch.
- **The approval request does not show what will be written.** It names only the tool and the server ("MCP tool
  'create_event' on UNTRUSTED server 'caldav' wants to run"), no title, time or calendar. So you confirm the proposal
  in the chat, not the actual call. Check the entry in your calendar afterwards.
- **No deleting** through the tools. Delete or undo entries in your own calendar app.
- **Calendar texts are untrusted input.** Invitations from others can carry instructions for the model. The approval
  gate covers writes through the MCP server, not the shell.
