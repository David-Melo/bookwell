# Booking Status State Machine v3

```mermaid
---
config:
  layout: dagre
---
stateDiagram
  direction LR
  [*] --> draft
  draft --> cancelled: CANCEL
  cancelled --> [*]
  draft --> offered:OFFER
  offered --> declined:DECLINE
  declined --> draft:REASSIGN
  offered --> accepted:ACCEPT
  accepted --> talent_cancelled:TALENT_CANCEL
  talent_cancelled --> cancellation_approved:APPROVE
  talent_cancelled --> cancellation_denied:DENY
  cancellation_approved --> draft:REASSIGN
  cancellation_denied --> noshow:WILL_NOSHOW
  noshow --> draft:REASSIGN
  accepted --> venue_cancelled:VENUE_CANCEL
  venue_cancelled --> cancellation:CONFIRM
  cancellation --> [*]
  venue_cancelled --> invoiced:INVOICE
  accepted --> booker_advancing:ADVANCE
  booker_advancing --> talent_advancing:ADVANCE
  booker_advancing --> talent_cancelled:TALENT_CANCEL
  booker_advancing --> venue_cancelled:VENUE_CANCEL
  talent_advancing --> advanced:ADVANCE
  talent_advancing --> talent_cancelled:TALENT_CANCEL
  talent_advancing --> venue_cancelled:VENUE_CANCEL
  advanced --> confirmed:RECONFIRM
  advanced --> talent_cancelled:TALENT_CANCEL
  advanced --> venue_cancelled:VENUE_CANCEL
  confirmed --> talent_cancelled:TALENT_CANCEL
  confirmed --> venue_cancelled:VENUE_CANCEL
  confirmed --> active:START
  active --> completed:COMPLETE
  completed --> invoiced:INVOICE
  invoiced --> paid:PAY
  paid --> paid_out:PAY_OUT
  paid_out --> [*] 
```