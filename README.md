# LittleA Meet node

People in a LittleA Meet meeting send sound and pictures to each other. To find each other
they need one machine that everybody can reach: the **node**. It introduces them, and passes
on what two of them cannot send each other directly. It cannot see or hear a meeting, or read
what is written there.

The app can be the node itself, on the host's computer. Run one on a machine of its own when:

- people elsewhere cannot reach your computer, because you cannot open a port in your router;
- the meeting has to go on when the host leaves, with a co-host;
- several people host meetings, at any time.

## What you need

- **A Linux machine with a public address and systemd**, such as the smallest one a hosting
  company rents. On 2026-12-25 one processor and 2 GB were enough for a meeting of 200: the
  node used a third of the processor and 160 MB.
- **An IPv4 address**, if everybody is to come. A machine that has IPv6 alone costs a little less and works
  for those whose network has IPv6 too; many offices, hotels and some homes have none.
- **One port open for both TCP and UDP**: 7443, unless you choose another. With UDP closed
  sound and pictures go by TCP, which is slower. Offices and hotels often let only port 443
  through, so choose that one when people come from there and nothing else uses it.
- **The package** for its processor, from [`packages`](packages): `x86_64` for Intel and AMD,
  `aarch64` for ARM. The program in it needs nothing else installed.

## Install it

Copy the package to the machine, and there, in the folder it is in:

```sh
tar xzf littlea-meet-node-*.tar.gz
cd littlea-meet-node-*/
sudo ./install.sh
```

On a machine with IPv4 you can fetch the packages there instead of copying one:

```sh
git clone https://github.com/nsdevaraj/meet-node.git
cd meet-node/packages
sha256sum -c littlea-meet-node-*-linux-$(uname -m).tar.gz.sha256
tar xzf littlea-meet-node-*-linux-$(uname -m).tar.gz
cd littlea-meet-node-*/
sudo ./install.sh
```

A machine that has IPv6 alone cannot do that, because GitHub has no IPv6. Fetch the package on your own
computer, and copy it from there.

It says the node's **link**, which begins with `littlea-node://`. From then on the node starts
with the machine, and again if it stops.

- A machine that does not know its public address, as at some hosting companies, asks for it:
  `sudo ./install.sh --address 203.0.113.7`. A name such as `meet.example.com` works too, and
  can move to another machine later. A machine with a private IPv4 address and a public IPv6 one
  asks too, and names the IPv6 one, for when it has no public IPv4 address. A name may have an IPv4 and an IPv6 address, when the IPv6 one is
  the machine's own.
- If the hosting company has a **firewall** of its own, open the port there as well, for TCP
  and for UDP. The one on the machine is opened for you.

### On AWS Lightsail, with IPv6

Lightsail is the part of Amazon's cloud that rents small machines at a fixed price. These steps
follow its documentation of 2026-12-27, and nobody has run a node there yet. The same package was
run on machines of other kinds, and calls over IPv6 went through it.

These are for its machine with IPv6 alone, the smallest of which is 3.50 dollars a month. **Everybody
who comes needs IPv6 too**, and so does the computer you log in from. `ping6 -c 3 google.com` in a
terminal gets answers where there is IPv6.

1. **Create an instance**: the Linux platform, *OS Only*, Ubuntu 24, and the smallest plan that is
   *IPv6-only*.
2. **Note its address**: the *Public IPv6* on the instance's page. It stays the same when the
   instance is stopped and started, and is lost when it is deleted.
3. **Open the port**: the instance's *Networking* tab, *IPv6 Firewall*, *Add rule*. Add
   *Custom*, *TCP*, 443, and then *Custom*, *UDP*, 443. Leave the rule for SSH, port 22.
4. **Get the key** for logging in: *Account*, *SSH Keys*, *Default keys*, the one of the
   instance's region.
5. **Copy the package there and log in**, from a folder on your own computer that has both the key and
   `littlea-meet-node-0.1.0-linux-x86_64.tar.gz`. Put the key's
   name and the instance's address in place of these. `scp` needs the quotes and the brackets,
   and `ssh` takes the address without them:

```sh
chmod 600 LightsailDefaultKey.pem
scp -i LightsailDefaultKey.pem littlea-meet-node-*-linux-x86_64.tar.gz "ubuntu@[2001:db8::7]:"
ssh -i LightsailDefaultKey.pem ubuntu@2001:db8::7
```

6. **Install it**, on the machine:

```sh
tar xzf littlea-meet-node-*.tar.gz
cd littlea-meet-node-*/
sudo ./install.sh --address 2001:db8::7 --port 443
```

**When somebody without IPv6 has to come**, choose *Dual-stack* instead, 5 dollars a month for the
smallest. An instance that runs is changed with *Change networking type*. Give it a static IP under
*Networking* on the left, or its IPv4 address changes when it is stopped and started. Add the two
rules under *IPv4 Firewall* as well, and install with `--address` and the static IP. The link is
another one then, and so are the invitations.

The smallest plan has 1 TB of traffic a month, and half of that in some regions, such as Mumbai and
Sydney. What comes in counts as well as what goes out. Beyond it, what goes out costs 9 cents
or more for each GB, so [set `--most`](#what-it-costs) to what you want to pay for.

An instance that is stopped still costs money. To end it, delete the instance, and its static
IP if it has one, which is charged for by itself once no instance has it.

## Use it

In LittleA Meet, paste the link under *Begin a meeting* and choose *Begin there*. The app
remembers it, and from then on *Begin* is enough. The
invitations you send then lead to the node, and guests need nothing else.

`sudo ./install.sh --link` says the link again. **Keep it among those who may host**: whoever
has it can hold meetings on your node, and use its traffic. It opens nobody's meeting.

**An invitation is not the link.** With one, a guest comes to that meeting and can hold none of
their own on your node. This needs the app and the node to be from 2026-12-26 or later:

- When the node is older, the app says so as the meeting begins. That invitation has the link in
  it, and every guest who gets it can hold meetings on your node. Install the newer package.
- Invitations that were sent before go on working, and have the link in them. To end that, give
  the node a new link, as below. The old invitations stop working then.

Apps and nodes of different versions meet while they speak one protocol. When they do not, whoever
comes is told who has to update. To update a node, install the newer package over the old one. The
link stays the same.

## What it costs

A machine like this costs about 5 to 10 dollars a month. Look at how much traffic is included,
because pictures are most of it.

- When people can connect to each other, little goes through the node: 2 percent of the
  pictures in the meeting of 200.
- When they cannot, all of it does. A large picture is about 1.1 Mbit/s for each person who
  watches it, a small one 0.2, and a shared screen 2.7.
- **`--most` is the limit**, in Mbit/s over all meetings, and is 100 unless you say otherwise.
  Passing on 100 Mbit/s for an hour is 45 GB. Beyond the limit people lose pictures, large
  faces first, and still hear each other. That order holds within a meeting: one that began earlier
  keeps what it has. What is written and sent as files is not counted.

```sh
sudo ./install.sh --most 40
```

## Look after it

| To | Do this |
| --- | --- |
| See whether it runs, and for how many | `systemctl status littlea-meet-node` |
| Read what it said | `journalctl -u littlea-meet-node` |
| Change the address, port or limit | `sudo ./install.sh` with the new one |
| Give it a new link, so that the old one stops working | `sudo rm /var/lib/littlea-meet-node/node.key`, then `sudo systemctl restart littlea-meet-node`, and `sudo ./install.sh --link` says the new one |
| Take it off | `sudo ./install.sh --remove`, and with `--key` nothing of it is left |

Its log has how many meetings and people there are, and no names or addresses.

A restart interrupts meetings for a few seconds. The apps come back by themselves, once the
host does.

## When it does not work

- **The app says it "cannot reach the meeting" or "the node".** The port is closed for TCP, or the
  address is wrong. From another machine, `nc -vz <address> 7443` says whether it is open.
- **Pictures take some seconds to come, or people get in and see and hear nobody.** The port is
  closed for UDP. That is the usual mistake in a hosting company's firewall, where the two are
  opened separately. An app or a node from before 2026-12-27 shows nothing then; newer ones go by
  TCP after 3 seconds.
- **It does not start.** `journalctl -u littlea-meet-node -n 20` says why. Most often another
  program has the port: choose another with `--port`. If the node's name has an IPv6 address
  that is not this machine's own, it says the same: take that address out of the name.
- **Somebody is on a network that lets no UDP out**, as in some offices. Sound and pictures then
  go by TCP, and come later. If they cannot get in at all, the network may let only port 443
  through: give the node that one.

## In a container

The [`Dockerfile`](Dockerfile) makes an image of the packages here, for an Intel, AMD or ARM machine. Put your
machine's public address in place of 203.0.113.7:

```sh
git clone https://github.com/nsdevaraj/meet-node.git
cd meet-node
docker build -t littlea-meet-node .
docker run -d --name littlea-node --restart unless-stopped --network host \
  -v littlea-node:/data littlea-meet-node 203.0.113.7 --most 100
docker logs littlea-node
```

The image is the program and nothing else. `--network host` lets it see people's own
addresses, and works on Linux. Its log begins with the link here, so keep the log to yourself.

For port 443, say `--port 443` at the end and `--user 0` before the name of the image: only root may use a
port that low.

The program runs as user 65532. Docker gives a new volume to that user. If you mount a folder
of the machine instead and the log says it *cannot keep the key*, give it the folder:
`sudo chown 65532:65532 <folder>`.

`cd ~/meet-node/packages/littlea-meet-node-*/
sudo ./install.sh --link`

`nc -vz 203.0.113.7 7443`

`LITTLEA_MEET_NODES="littlea-node://first… littlea-node://second…" packaging/macos/package-meet.sh`

`LITTLEA_MEET_NODES="littlea-node://first… littlea-node://second…" packaging/ios/package-meet.sh --team GYB67KYAAB --install 00008120-001C021E3ED2201E`

## What is here

| | |
| --- | --- |
| [`packages`](packages) | The program for each kind of processor, with its installer, its service and the licences of what is in it. A `.sha256` file beside each has its checksum |
| [`Dockerfile`](Dockerfile) | The same in a container |

## Licence

LittleA is under the [MIT licence](LICENSE-MIT) or the [Apache licence 2.0](LICENSE-APACHE), as you
choose. `THIRD_PARTY_LICENSES.txt` and `THIRD_PARTY_RUST.txt` in each package have those of the
software it is built with.

