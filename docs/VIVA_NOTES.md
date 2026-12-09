# Viva preparation

**What is a process?** A patient consultation is a simulated process with arrival, burst, priority and state.

**What is preemption?** Interrupting an unfinished consultation, releasing its simulated resources and rescheduling it.

**SJF vs SRTF?** SJF waits for the running job to finish; SRTF can interrupt for a shorter remaining job.

**Why Round Robin?** A time quantum spreads CPU access among ready jobs. Small quantum increases scheduling overhead.

**What is starvation?** A job waits excessively because other jobs repeatedly outrank it. Aging improves its rank over time.

**Why MLFQ?** Multiple feedback queues prioritize short interactive jobs and demote jobs that consume their slice; promotions counter long waits.

**What is a context switch?** A scheduling interruption; this simulator counts forced switches and time-slice/demotion events.

**How do First, Best and Worst Fit differ?** Select the first adequate, smallest adequate, or largest adequate free ward block respectively.

**What is external fragmentation?** Total free capacity is spread over separate holes; a large request may not fit despite sufficient total free space.

**What does Banker check?** Whether there exists a sequence where all processes can finish given available and maximum claims.

**What is deadlock?** Processes wait cyclically for each other's resources. The graph demo detects cycles using DFS.

**Why two engines?** Bash demonstrates shell/OS concepts; JavaScript allows a static offline/online browser demo. A parity suite checks deterministic output.

**Is this a real hospital scheduler?** No; all resources, severity and times are educational abstractions.
