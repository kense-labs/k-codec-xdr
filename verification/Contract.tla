---- MODULE Contract ----
\* sync: 79d4b0a24c83e34a5e660149fe5cee8c9d4b7683
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@79d4b0a
\* anchor accepted: verification/model.k:5@79d4b0a
\* anchor post: verification/model.k:5@79d4b0a
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,5,9,13,15,17,21}
Observed == {1,5,9,13,15,17,21}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@79d4b0a
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
