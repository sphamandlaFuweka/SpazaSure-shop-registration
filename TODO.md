# SpazaSure — TODO

## P0 · Security (must fix before public release)

- [x] **Move Dialogflow credentials server-side.**
  Moot — Dialogflow removed entirely. `dialog_flow_auth.json` deleted from project and assets.

- [x] **Remove client-side EmailJS call.**
  Moved to Supabase Edge Function `send-complaint-email`. Credentials stored as project secrets.

## P1 · Supply Chain

- [x] **Vendor or replace the `dialog_flowtter` fork.**
  Resolved — `dialog_flowtter` removed from `pubspec.yaml` entirely along with Dialogflow.

## P2 · Architecture

- [x] **Evaluate replacing Dialogflow with a stepper UI.**
  Done — replaced with a 6-step `AnimatedSwitcher` complaint form in `chatbot_screen.dart`. Dialogflow dependency removed.
