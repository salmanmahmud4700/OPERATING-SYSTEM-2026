# Architecture

CSV and config -> Bash CLI -> AWK deterministic unit-tick scheduler -> data.js -> browser dashboard. The local snapshot also exports monitoring CSV and algorithm comparison text. JavaScript engine mirrors the AWK scheduling, memory, banker and deadlock logic. Native Canvas/SVG charts do not need a network. QR tokens contain only a synthetic patient ID.

A doctor is an execution slot; a patient is a job. At each minute the scheduler selects eligible jobs subject to bed, ICU, OT and ventilator limits. Every active consultation reserves one bed. Critical patients also reserve one ICU slot and one ventilator; urgent/critical Surgery patients reserve an OT slot. These are deliberately simplified educational rules. Resources release on completion or preemption. Where staffing covers all departments, one doctor per department is reserved and extras are generalists; with fewer doctors, all are generalists. This avoids inaccessible departments. The ward-fit experiment is a separate static memory-placement model; its requested block size is 1/2/3 by severity, not a literal clinical bed requirement. Banker and resource graph demonstrations are separate safety experiments, not clinical policy.

The dashboard replays the exported timeline in Local mode; Demo mode recomputes a new timeline with JS. No actual OS processes or hospital devices are controlled.
