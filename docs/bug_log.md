# Bug Log

## Bug 1: stop bit wrong on half the bytes

**What happened:** The wire should go back to 1 at the end of every byte. On half of them it stayed at 0.

**How I found it:** My testbench sends all 256 bytes. 128 failed, and every one of them ended on a 0.

**Cause:** I never said what `tx` should be in the stop state, so it kept its last value (an inferred latch).

**Fix:** Added `default: tx = 1;`. All 256 bytes pass now.
