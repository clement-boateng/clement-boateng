[← Back to project](../README.md) | [IT Support Portfolio](../../../README.md)

# Joining a Windows 11 Computer to the Domain

## 1. Verify connectivity to the server

On the Windows 11 client, I tested network reachability to the server before attempting to join the domain.

```cmd
ping 192.168.1.10
```

![Command Prompt ping showing four replies and zero percent packet loss](../images/domain-join/01-server-connectivity.png)

*All four ICMP requests received replies, with 0% packet loss.*

## 2. Configure the client's DNS server

In the network adapter's Internet Protocol Version 4 (TCP/IPv4) Properties, I left automatic IP address assignment selected and manually set the preferred DNS server to `192.168.1.10`.

![IPv4 properties showing the preferred DNS server set to 192.168.1.10](../images/domain-join/02-configure-client-dns.png)

*Client DNS configuration.*

I then tested domain name resolution:

```cmd
nslookup opt.local
```

![DNS lookup returning opt.local at 192.168.1.10 after two timeout messages](../images/domain-join/03-domain-dns-lookup.png)

*The lookup identified SERVER_1.opt.local as the DNS server and eventually returned 192.168.1.10 for the domain. Two timeout messages were also present; the evidence does not show their cause or resolution.*

## 3. Open the local Active Directory domain-join workflow

I opened **Settings > Accounts > Access work or school** on the Windows 11 client and selected **Connect**.

![Access work or school settings with the Connect button](../images/domain-join/04-access-work-or-school.png)

I selected **Join this device to a local Active Directory domain**, rather than the Microsoft Entra ID option.

![Work or school account setup displaying the local Active Directory domain option](../images/domain-join/05-select-local-active-directory.png)

I entered `opt.local` in the Join a domain dialogue.

![Join a domain dialogue with opt.local entered](../images/domain-join/06-enter-domain-name.png)

## Results and validation

- Network reachability was demonstrated.
- The client DNS server was configured and the lookup returned the expected domain address, after timeouts.
- The local Active Directory domain-join workflow was initiated and the domain name entered.
- The supplied screenshots end before the join completion dialogue. They do not directly establish the client's final domain membership, restart or AD computer-object location.

The password-reset guide separately shows a directory-account password change on Windows 11, but it does not identify the device's domain membership explicitly.

To complete the evidence, capture the joined domain in Windows system information or a read-only domain membership query, and the corresponding computer object in ADUC. The following diagnostic commands are examples of additional validation, not commands recorded as executed in this lab:

```powershell
# Check whether the Windows client is a domain member.
Get-CimInstance Win32_ComputerSystem | Select-Object Name, Domain, PartOfDomain

# Check the DNS SRV records used for locating domain controllers.
Resolve-DnsName -Name _ldap._tcp.dc._msdcs.opt.local -Type SRV
```

The first command distinguishes actual domain membership from entering a domain name in the join dialogue. The second helps investigate domain controller discovery if DNS timeouts persist.