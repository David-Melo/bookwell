import { setup } from "xstate";

export const bookingStatusMachine = setup({
  types: {} as {
    context: Record<string, never>;
    events:
      | { type: "CANCEL" }
      | { type: "OFFER" }
      | { type: "DECLINE" }
      | { type: "REASSIGN" }
      | { type: "ACCEPT" }
      | { type: "TALENT_CANCEL" }
      | { type: "APPROVE" }
      | { type: "DENY" }
      | { type: "WILL_NOSHOW" }
      | { type: "VENUE_CANCEL" }
      | { type: "CONFIRM" }
      | { type: "INVOICE" }
      | { type: "ADVANCE" }
      | { type: "START" }
      | { type: "COMPLETE" }
      | { type: "PAY" }
      | { type: "PAY_OUT" };
  },
}).createMachine({
  id: "bookingStatus",
  initial: "draft",
  states: {
    draft: {
      on: {
        CANCEL: { target: "cancelled" },
        OFFER: { target: "offered" },
      },
    },

    offered: {
      on: {
        DECLINE: { target: "declined" },
        ACCEPT: { target: "accepted" },
      },
    },

    declined: {
      on: {
        REASSIGN: { target: "draft" },
      },
    },

    accepted: {
      on: {
        TALENT_CANCEL: { target: "talent_cancelled" },
        VENUE_CANCEL: { target: "venue_cancelled" },
        ADVANCE: { target: "advanced" },
      },
    },

    talent_cancelled: {
      on: {
        APPROVE: { target: "cancellation_approved" },
        DENY: { target: "cancellation_denied" },
      },
    },

    cancellation_approved: {
      on: {
        REASSIGN: { target: "draft" },
      },
    },

    cancellation_denied: {
      on: {
        WILL_NOSHOW: { target: "noshow" },
      },
    },

    noshow: {
      on: {
        REASSIGN: { target: "draft" },
      },
    },

    venue_cancelled: {
      on: {
        CONFIRM: { target: "cancellation" },
        INVOICE: { target: "invoiced" },
      },
    },

    advanced: {
      on: {
        TALENT_CANCEL: { target: "talent_cancelled" },
        VENUE_CANCEL: { target: "venue_cancelled" },
        START: { target: "active" },
      },
    },

    active: {
      on: {
        COMPLETE: { target: "completed" },
      },
    },

    completed: {
      on: {
        INVOICE: { target: "invoiced" },
      },
    },

    invoiced: {
      on: {
        PAY: { target: "paid" },
      },
    },

    paid: {
      on: {
        PAY_OUT: { target: "paid_out" },
      },
    },

    cancelled: { type: "final" },
    cancellation: { type: "final" },
    paid_out: { type: "final" },
  },
});
