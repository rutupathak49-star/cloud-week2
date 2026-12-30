# Day 7: files, users and IP addresses

## Users and groups
- Nobody should work as root all day, because: one typing mistake can hit the whole system
- If I forget the a in usermod -aG, this happens:the user is removed from all other extra groups and stays only in the groups I typed.

## My IP addresses (only the first two parts, like 192.168.x.x)
- Laptop, private:10.171.x.x
- Phone on Wi-Fi, private:192.168.x.x
- Codespace, private:10.0.x.x
- Laptop, public:152.56.x.x
- Phone on mobile data, public:152.56.x.x
- Codespace, public:4.240.x.x
- Laptop and phone on the same Wi-Fi share one public address, because:Both devices use the same router to access the internet. The router uses NAT (Network Address Translation) to allow multiple devices to share one public IP address.
- Does the shop's database server need a public address, and why:No, the shop's database server does not need a public IP address if it is accessed through a private network. Keeping it private improves security and prevents direct access from the public internet.

## For my mentor
- The hardest part today:understanding and remembering commands
- One question I still have:do we need to remember each and every commands?
