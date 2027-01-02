[← Back to IT Support Portfolio](../../README.md)

# Group Policy and Security Management

## Project Overview

Optimist Technology needs consistent security settings across its employee workstations and the ability to apply tighter restrictions where departments handle sensitive data. In this Active Directory lab, I used Group Policy to manage domain account security, harden workstations, apply departmental restrictions, standardise the desktop and deploy software to domain-joined employee computers.

## 1. Domain Password Policy

I configured password requirements in the **Default Domain Policy** so they would apply to domain accounts across the organisation.

| Policy | Configuration | Rationale |
| --- | --- | --- |
| Minimum password length | 14 characters | Makes passwords harder to guess through brute-force attacks by increasing the number of possible combinations. |
| Password must meet complexity requirements | Enabled | Requires passwords to meet Windows complexity rules. |
| Enforce password history | 24 passwords | Prevents reuse of the previous 24 passwords. |
| Minimum password age | 1 day | Prevents users from quickly cycling through passwords to get around the history requirement. |
| Maximum password age | 0 days | Removes scheduled password expiry. |
| Store passwords using reversible encryption | Disabled | Avoids storing passwords in a reversible form. |

![Default Domain Policy showing password length, complexity, history, age and reversible encryption settings](images/domain-password-policy.png)

## 2. Domain Account Lockout Policy

I also configured account lockout in the **Default Domain Policy** to limit repeated password guessing against domain accounts.

| Policy | Configuration |
| --- | --- |
| Account lockout threshold | 10 invalid sign-in attempts |
| Account lockout duration | 15 minutes |
| Reset account lockout counter after | 15 minutes |

The threshold leaves room for occasional typing errors. The counter resets after a 15-minute interval without a failed attempt, and a locked account unlocks after 15 minutes without help-desk intervention.

![Default Domain Policy showing the lockout threshold, duration and reset interval](images/domain-account-lockout.png)

## 3. Workstation Security Policy

I created the `Workstation Security Policy` GPO to lock unattended workstations automatically.

| Setting | Configuration |
| --- | --- |
| Interactive logon: Machine inactivity limit | 900 seconds (15 minutes) |
| Configuration type | Computer Configuration |
| Target | Employee computer OUs |

Computer Configuration applies the lock regardless of who signs in. Linking the GPO to employee computer OUs keeps the workstation setting scoped to those devices.

![Workstation Security Policy with a machine inactivity limit of 900 seconds](images/workstation-inactivity-limit.png)

## 4. Departmental USB Storage Restrictions

I created `USB Storage Restriction Policy` for Finance, where staff may handle payroll records, banking details and financial reports. Restricting removable storage reduces opportunities for unauthorised data transfers and malware introduced through removable media.

| Setting | Configuration |
| --- | --- |
| All Removable Storage classes: Deny all access | Enabled |
| Configuration type | User Configuration |
| Target | Finance department OU |

User Configuration is intended to make the restriction follow Finance employees when they sign in to domain-joined computers. A separate GPO lets IT apply the restriction to Finance while other departments retain access where their work requires it.

![Group Policy editor showing that denial of access to all removable storage classes is enabled](images/removable-storage-deny-all.png)

## 5. Corporate Desktop Wallpaper Policy

I configured `Corporate Desktop Wallpaper Policy` to give employees a consistent desktop background. I stored the wallpaper on Windows Server in the `CorporateAssets` share and gave Domain Users read-only access through both share and NTFS permissions.

| Setting | Configuration |
| --- | --- |
| Desktop Wallpaper | Enabled |
| Wallpaper style | Fill |
| Configuration type | User Configuration |
| Shared folder | `CorporateAssets` |
| Target | Employee user OUs |

A UNC network path lets domain-joined computers retrieve the wallpaper when employees sign in. The central share gives administrators one location to update, and read-only permissions protect the file from employee changes or deletion.

![The wallpaper policy link in the lab OU in Group Policy Management](images/wallpaper-policy-link.png)

## 6. Microsoft Defender Antivirus Policy

I created `Microsoft Defender Antivirus Policy` under Computer Configuration and linked it to employee computer OUs so endpoint protection would apply regardless of who signed in.

| Setting | Configuration |
| --- | --- |
| Turn off Microsoft Defender Antivirus | Disabled |
| Turn off real-time protection | Disabled |
| Turn on behavior monitoring | Enabled |
| Scan all downloaded files and attachments | Enabled |

I disabled the two settings that turn off Defender and real-time protection. I enabled behaviour monitoring to help detect suspicious process activity and enabled scanning of downloaded files and attachments to help catch malware as files arrive.

![Microsoft Defender Antivirus editor showing the policy that turns off antivirus set to Disabled](images/defender-antivirus-setting.png)

![Defender real-time protection settings showing behaviour monitoring and download scanning enabled](images/defender-real-time-settings.png)

## 7. Windows Update Policy

I configured `Windows Update Policy` to download available updates automatically and schedule installation on employee workstations.

| Setting | Configuration |
| --- | --- |
| Configure Automatic Updates | Enabled |
| Automatic updating option | Auto download and schedule the install |
| Scheduled installation day | Every day |
| Scheduled installation time | 03:00 |
| Turn off auto-restart for updates during active hours | Enabled |
| Active hours | 08:00–18:00 |
| Target | Employee computer OUs |

The daily 03:00 schedule gives workstations a regular opportunity to install updates outside working hours when they are available. Active hours reflect the lab's assumed workday and prevent automatic update restarts during that window.

## 8. Software Deployment Policy

I used Group Policy Software Installation to deploy **Google Chrome**. I stored the MSI in the `SoftwareDeployment` share on Windows Server and assigned the package through `Software Deployment Policy`.

| Setting | Configuration |
| --- | --- |
| Application | Google Chrome |
| Installation package | 64-bit MSI |
| Deployment method | Assigned |
| Configuration type | Computer Configuration |
| Shared folder | `SoftwareDeployment` |
| Target | Employee computer OUs |

Computer assignment lets eligible workstations install the package at startup without employee action. I used a UNC path and granted Domain Computers read-only access through both share and NTFS permissions so their computer accounts could retrieve the MSI.

![Group Policy Software Installation showing the Assigned deployment method selected](images/msi-assigned-deployment.png)

![Software Deployment Policy shown in Group Policy Management](images/software-deployment-policy-link.png)

## Summary of Configured Group Policies

| GPO | Purpose | Target |
| --- | --- | --- |
| Default Domain Policy | Password and account lockout settings | Domain |
| Workstation Security Policy | Automatic screen locking | Employee computers |
| USB Storage Restriction Policy | Removable storage restrictions | Finance users |
| Corporate Desktop Wallpaper Policy | Consistent desktop branding | Employee users |
| Microsoft Defender Antivirus Policy | Endpoint malware protection | Employee computers |
| Windows Update Policy | Automated updates and restart scheduling | Employee computers |
| Software Deployment Policy | Centralised Google Chrome installation | Employee computers |

## Skills Demonstrated

- Creating and configuring Group Policy Objects (GPOs)
- Managing domain password and account lockout settings
- Linking policies to organisational units and choosing user or computer scope
- Applying risk-based restrictions to a department
- Hardening workstations and configuring Microsoft Defender Antivirus
- Managing Windows updates and restart schedules
- Standardising desktop settings through a central share
- Configuring share and NTFS permissions for user and computer accounts
- Assigning MSI packages for centralised software deployment
