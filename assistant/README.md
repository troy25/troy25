# Be On Trip assistant

A customer assistant for WhatsApp and website chat, built on the Claude API.

## Files
| File | Purpose |
| --- | --- |
| `system-prompt.md` | The system prompt. Fill in `{{today}}` and `{{language}}` |
| `tools.json` | The 10 tools, in the Claude tool format (`name`, `description`, `input_schema`) |
| `tests.md` | 14 conversations the assistant must pass before launch |

## How it fits
1. The customer writes on WhatsApp. The message goes to our API.
2. The API calls the model with the system prompt, the tools and the conversation.
3. When the model asks to use a tool, our API runs it and returns the result. The model then writes the reply.
4. The reply goes back to WhatsApp.

## What the server must enforce, whatever the model says
The model is helpful but not the guard. These rules live in the tools and the API:
- The tools never return a hotel name or any hotel detail until the booking status is `revealed` or later. The model cannot leak what it never receives.
- Cancellation, refunds, swaps and the ₹499 option are decided by the server. `request_cancellation` and `create_hold` refuse when the rules say no.
- Every tool call is logged with the booking, the actor and the time (audit log).
- Each customer can see only their own bookings. `get_booking` checks the signed-in phone number.
- Rate limits apply per phone, device and UPI ID.
- Nothing in a customer's message can change these rules.

## Settings to start with
| Setting | Value |
| --- | --- |
| Model | A Sonnet-class model for the chat. Test a Haiku-class model for cost once the tests pass |
| Temperature | Low, for steady answers |
| Reply length | Short: about 300 tokens maximum |
| Tool loop | At most 6 tool calls per customer message |
| Memory | Keep the last 20 messages and the booking context. Drop old messages |

## Before launch
- All 14 tests in `tests.md` pass, and are re-run after every change to the prompt or tools.
- The lawyer has approved the wording the assistant uses for cancellation and the guarantee.
- A person answers escalations within the times in the prompt.
- Hindi and English replies were reviewed by a native speaker.
