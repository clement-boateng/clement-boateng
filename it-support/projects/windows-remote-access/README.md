[← Back to IT Support Portfolio](../../README.md)

# Windows Remote Access with Remote Desktop and Quick Assist

## Overview

If one technician is checking DNS on a shared server and another needs to review Active Directory, each can connect from their own workstation using a separate administrative account. A help-desk call has a different starting point. When a user needs help with something already on their screen, the technician can use Quick Assist to see the problem as the user sees it.

I practised both workflows in a Windows lab. I connected from a Windows 11 workstation to Windows Server, reversed the connection to reach the workstation from the server, and used Quick Assist to share and control the Windows 11 screen with the user's approval.

## Lab Environment and Tools

| Component | Configuration |
| --- | --- |
| Server | Windows Server 2025 with Active Directory Domain Services |
| Workstation | Windows 11 Pro |
| Remote administration | Remote Desktop Connection (`mstsc`), Server Manager, Active Directory Users and Computers and `ipconfig` |
| User support | Microsoft Quick Assist on the helper PC and the Windows 11 workstation |

## 1. Connect from Windows 11 to Windows Server

1. On Windows Server, I opened **Server Manager → Local Server** and confirmed that **Remote Desktop** was enabled.
2. In Active Directory Users and Computers, I checked that Sarah's lab account belonged to both **IT Support** and **Domain Admins**.
3. From Windows 11, I opened **Remote Desktop Connection**, entered the server's IPv4 address and signed in with Sarah's domain account.
4. After the server desktop loaded, I opened **Server Manager** inside the remote session. Its dashboard showed AD DS, DHCP and DNS, confirming that I had reached the intended server.

![Server Manager dashboard open in the Remote Desktop session from Windows 11](images/server-manager-over-rdp.png)

Windows Server supports up to two concurrent Remote Desktop connections for administration by default. In a shared support team, two authorised administrators can each sign in from their own workstation with their own account. This lab run verified Sarah's connection. [Microsoft guidance on administrative connections](https://learn.microsoft.com/en-us/troubleshoot/windows-server/remote/troubleshoot-remote-desktop-disconnected-errors#remote-connections-for-administration)

## 2. Connect from Windows Server to Windows 11

1. On the Windows 11 Pro workstation, I ran `ipconfig` and checked the IPv4 address for its Ethernet adapter. For this direction, the workstation was the Remote Desktop host and needed inbound Remote Desktop enabled under **Settings → System → Remote Desktop**. [Microsoft Remote Desktop setup guide](https://learn.microsoft.com/en-us/windows-server/remote/remote-desktop-services/remotepc/remote-desktop-allow-access)
2. On Windows Server, I opened **Remote Desktop Connection**, entered the workstation's IPv4 address and signed in with an authorised lab administrator account.
3. The Windows 11 desktop opened in a Remote Desktop window over Server Manager. This confirmed that the workstation was reachable from the server and accepted the sign-in.

![Windows 11 desktop open in a Remote Desktop window on Windows Server](images/windows-11-over-rdp.png)

## 3. Assist a Windows 11 user with Quick Assist

1. On the helper PC, I opened **Quick Assist**, selected **Help someone** and signed in with a Microsoft account to generate a temporary security code.
2. On the Windows 11 workstation, I entered the code under **Get help** and selected **Submit**. The workstation showed a **Connecting** screen while the session was being set up.
3. The user approved screen sharing. From the helper PC, I requested control, and the user approved that separately. I confirmed that control was active when Quick Assist displayed **Stop control** in the helper toolbar and **Cancel control** on the workstation.

| Helper PC | Windows 11 workstation |
| --- | --- |
| ![Quick Assist start screen with the Help someone button](images/quick-assist-start.png) | ![Quick Assist Get help screen where the user submits the code](images/quick-assist-enter-code.png) |
| ![Quick Assist shows the helper where to find the temporary code](images/quick-assist-share-code.png) | ![Quick Assist connecting on the user's workstation](images/quick-assist-connecting.png) |

Quick Assist shares the user's active desktop. The user can keep watching, cancel control or end the session. That makes it useful for walking someone through an issue while they stay involved. [Microsoft Quick Assist guide](https://support.microsoft.com/en-gb/windows/apps/solve-pc-problems-remotely-using-quick-assist)

## What I Learnt

- **Remote Desktop** depends on the destination being reachable, accepting Remote Desktop connections and allowing the account to sign in. Reversing the connection changed which machine had to meet those requirements.
- **Quick Assist** is suited to live support when a user can approve access to the session they are already using. Screen sharing gives the technician a chance to diagnose the issue before asking for control.
- I used an elevated domain account for the server sign-in in this lab. For day-to-day support, I would use a named account with only the permissions required for the task.
