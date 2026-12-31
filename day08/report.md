# Day 8: permissions, processes and subnets

## Permissions
- chmod 640 allows the owner, the group and all others this:chmod 640 allows the owner, the group and all others this: The owner can read and write, the group can only read, and others can do nothing.
- The password file gets 600, because:The password file gets 600, because: It holds a secret, so only the owner should read and change it. The group and others get no access.

## Processes
- The program that ate the processor:stock-sync.sh
- I stopped it with this command:kill 11991
- "Address already in use" means:Another program is already using that port, so I must stop it or choose another port.

## Subnets
- The subnet I chose for Sales, and why this size:192.168.20.0/26, because Sales has 50 devices; /26 gives 62 usable addresses, while /27 gives only 30.

## For my mentor
- The hardest part today:ip adresses calculations
- One question I still have:do we need to remember all of these addresses?
