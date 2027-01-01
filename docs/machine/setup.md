# Measurement machine setup

Status: draft. The commands have not been run yet.

Machine: AMD Ryzen 5 5600H, Debian, kernel 6.12.

## Decision and residual risk

The existing installation stays, including its desktop and the owner's account. The runner uses a separate unprivileged user. Required tools are installed afterward.

Residual risk: a job that escalates privileges can reach the owner's data and credentials, and through them the repositories of the organization. The desktop also adds measurement noise. A dedicated minimal installation would remove both.

**Do not register the runner until the project owner has explicitly confirmed this risk and every check in "Before registering the runner" passes.**

## 1. Tools

```bash
sudo apt install linux-perf nftables
```

Benchmarks run natively. Install `podman uidmap passt` only if a toolchain does not run natively.
Pin the versions of the system packages that toolchains use, and record them with each measurement.

## 2. Runner user

```bash
sudo adduser --disabled-password --gecos "" jm-runner
sudo chmod 700 /home/*
```

- `jm-runner` is not a member of `sudo`, `docker`, or any other privileged group. Membership in `docker` equals root.
- Benchmark programs run directly as this user, without a container boundary. Only reviewed code may run on this machine; never run code from fork pull requests here.
- A container image used as an exception runs with rootless Podman.
- No secrets are stored for this user.

## 3. Reading energy counters

Energy counters are readable by root only. The only privileged command for `jm-runner` is `rapl`:

- `rapl` is installed root-owned in a directory only root can write to.
- `rapl` opens the counters, then drops to the calling user before it starts any command.
- A `sudoers` rule allows exactly this binary. Add it only after `rapl` has tests for dropping privileges.

## 4. Network

Block the runner user from private networks. DNS must stay reachable, so allow your resolver explicitly.

```
table inet joulemark {
  chain output {
    type filter hook output priority 0; policy accept;
    meta skuid "jm-runner" ip daddr <resolver> meta l4proto { tcp, udp } th dport 53 accept
    meta skuid "jm-runner" ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16, 169.254.0.0/16 } reject
    meta skuid "jm-runner" ip6 daddr { fc00::/7, fe80::/10 } reject
  }
}
```

A separate network segment on the router is stronger than this host rule.

Disk encryption: check whether the existing installation is encrypted. Adding it later requires a reinstall.

## 5. Quiet system for a measurement

These settings do not survive a reboot. The measurement job applies and verifies them.

```bash
echo 0 | sudo tee /sys/devices/system/cpu/cpufreq/boost
echo performance | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
sudo systemctl isolate multi-user.target   # stops the desktop
```

No one works on the machine while a measurement runs. Automatic updates are paused for that time.

## Before registering the runner

- [ ] `sudo -u jm-runner ls /home/<owner>` is denied.
- [ ] `id jm-runner` shows no privileged group.
- [ ] From `jm-runner`, a device in the home network is not reachable and `github.com` is.
- [ ] `sudo bash machine/check-values.sh` reports all values.
- [ ] Workflow runs from external contributors require approval in `pipelines`.
- [ ] The owner has confirmed the residual risk.
