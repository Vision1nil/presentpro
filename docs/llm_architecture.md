# PresentPro - LLM Integration (Feature)

## Goal

Keep real-time coaching deterministic and low-latency while using an LLM for richer post-session feedback.

---

## Proposed Split

**Real-time (rules-based):**
- Gesture badges and posture prompts.
- Filler word counts and pace meter.
- Clear, predictable feedback with minimal latency.

**Post-session (LLM):**
- Analyze transcript plus session metrics.
- Provide higher-level coaching, rewrites, and practice drills.
- Summarize strengths, weaknesses, and next steps.

---

## Input to LLM

Send a compact payload after the session:
- Full transcript.
- Session metrics summary (gesture durations, pace stats, filler counts).
- Key timestamps (peaks, problem windows).
- Session mode (freeform, timed, interview, etc.).

---

## Output from LLM

Expected response fields:
- 3 strengths.
- 3 improvement areas.
- 3 actionable edits (phrase-level rewrites).
- 2-3 targeted practice drills.
- Optional audience-specific advice.






The LLM should be router based. for now we are going to have 5 topics that the llm will be giving feedback on:
1) DECA
2) Class presentations 
3) Job Interviews
4) x

This spec is for the self practicing mode. for each of the topics we will have a different system prompt that is sent to the ai agent. there will also be an initial router agent which develops part of the prompt and combines it with the system prompt to send to the ai. 

basically i want to start with an initial router agent that takes the info (prompt that is inputted, what type of presentation they are giving (this is used to determine which ai agent prompt you go to) and generates a prompt explaining what the user is talking about and sends it to the correct agent (i will call the different types of agents domains, and main agent as router)). after this prompt is generated, it is sent alongside the transcript (with the timestamps) and the filler word count (along with the other stuff that is tracked in the database about their general speech patterns) oh and the realtime feedback that is given (timestamps + plus type of feedback given limited to 1 thing every 10 seconds - this is something that will come later and needs to be implemented). using all of this each of the domains will pair it with feedback specialized for the type of presentation they are giving feedback to. first message will be structured as the output from llm above

first domain we will fully be working out will be deca. since there is minimal info in the prompt currently about the scenario (and it is opptional - how about lets make it so that you have to explain in at least 10 words what teh scenario is about) we need to have a decent set of info and thing that it can give feedback on, things like timing, question responses, their idea and how its relevant to the prompt, filler words, how confident they are being etc