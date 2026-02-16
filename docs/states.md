stateDiagram-v2
    %% --------------------
    %% CORE OFFER FLOW
    %% --------------------

    [*] --> Draft

    Draft --> Offer : create offer
    Offer --> Offered

    Offered --> Accepted : Accept
    Offered --> Declined : Decline

    Declined --> Draft : revise / retry

    %% --------------------
    %% ACCEPTED → ADVANCE → COMPLETE
    %% --------------------

    Accepted --> Advance
    Advance --> Advanced

    Advanced --> Complete : event completed
    Complete --> Completed

    %% --------------------
    %% POST-COMPLETION FINANCIAL FLOW
    %% --------------------

    Completed --> Invoice
    Invoice --> Invoiced

    Invoiced --> Pay
    Pay --> Paid

    Paid --> Payout
    Payout --> TalentPaid

    %% --------------------
    %% CANCELLATION PATHS (AFTER ACCEPTED)
    %% --------------------

    Accepted --> TalentCancel
    Accepted --> VenueCancel

    %% Talent cancels
    TalentCancel --> CancellationAccepted : venue/agency accepts
    TalentCancel --> CancellationDenied : venue/agency denies

    CancellationAccepted --> Draft : auto-populate replacement option
    CancellationDenied --> Draft : propose replacement or no-show

    %% Venue cancels
    VenueCancel --> Cancellation

    %% --------------------
    %% TIME-BASED CANCELLATION LOGIC (NOTES)
    %% --------------------

    note right of VenueCancel
        If 30+ days out:
        -> Cancellation (no payout)

        If 0–29 days:
        -> 7–29 days = 50%
        -> 0–7 days = 100%
    end note

    %% --------------------
    %% BUSINESS RULE NOTES
    %% --------------------

    note left of Offer
        DJs should be offerable to multiple DJs at once.
        Once one accepts:
        - Others auto-disappear OR
        - Offers shown in priority order
    end note

    note right of Advance
        Contract (if applicable)
        Riders acknowledged (if applicable)
        Travel approved (if applicable)
        Heading into final confirmation phase
    end note

    note right of Complete
        Ask for:
        - final invoice
        - final set list
        - risk acknowledgment
    end note
