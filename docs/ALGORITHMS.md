# Algorithms

- FCFS: earliest arrival, then patient ID. Non-preemptive.
- SJF: shortest original consultation burst, non-preemptive.
- SRTF: shortest remaining consultation time; may preempt.
- RR: rotate ready patients after configurable quantum.
- Priority NP/P: severity ranks Critical, Urgent, Normal; non-preemptive or preemptive.
- Aging: accumulated waiting reduces numerical priority at configured intervals, bounded at Critical rank.
- MLFQ: three levels, quantum Q then 2Q; last level FCFS; long-waiting jobs promoted after 4 aging intervals.

Resource feasibility and department compatibility constrain all algorithms. An explicit emergency ID overrides the rank while eligible. Tie-breaking is deterministic. AWK uses repeated scanning, O(T(N²+ND)) worst case; JS uses sorted eligible jobs O(T(N log N+ND)). T is simulated makespan, N patients, D doctors. Segment storage is O(TD) worst case, patient state O(N). Memory fits scan W wards per patient: O(NW) plus arrival ordering. Banker's algorithm is O(N²R) worst case for R resource types. The supplied graph detector scans edges per DFS node, O(VE) worst case; cycles indicate deadlock for the single-instance demonstration.

Waiting = finish − arrival − burst. Turnaround = finish − arrival. Response = first start − arrival. Utilization = busy doctor minutes / (doctors × makespan). Throughput = completed / makespan. Fairness uses Jain's index on wait+1; it measures equality of waiting, not absolute speed or clinical fairness. Switch count includes quantum/demotion events even when the same patient resumes. The recommendation is a rule-based heuristic, not a guarantee; compare actual measured outcomes.
