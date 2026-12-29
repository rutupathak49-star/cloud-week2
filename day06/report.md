# Day 6: Linux and the path of a web request

## The case: why did orders fail?
- Failed requests, how many:6
- Page that failed:/order
- First failure, time:10:14:00
- Last failure, time:10:21:00
- Cause, from error.log:no space left on device(disk space is full)
- So that it doesn't happen again, I would:set an alaram when the disk space is 80% full,delete the old logs automatically

## Web request
- Slowest stage in my timing (DNS, TCP, TLS or answer):TLS – 0.022087 seconds
- What a listener can read with http but not with https:The exact page visited, passwords and the content being transmitted.

## For my mentor
- The command I will use most, and why:grep, because it helps me find specific errors or information in large log files.
df -h because it helps me check available disk space and identify storage problems.
- One question I still have:how to monitor disk space,how old one will delete automatically?
How do AWS security groups control incoming and outgoing network traffic?
