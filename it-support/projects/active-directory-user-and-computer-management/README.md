[← Back to IT Support Portfolio](../../README.md)

# Active Directory User and Computer Management

## Overview

This project demonstrates practical IT support and system administration in an Active Directory lab. I organised directory objects by department, created security groups, provisioned user accounts manually and through PowerShell, configured a Windows 11 client for domain joining, and practised common account lifecycle tasks.

The work simulates administrative responsibilities in an organisation, including employee onboarding, password recovery and employee offboarding.

## Objectives

- Build a departmental organisational unit (OU) hierarchy for users and computers.
- Create departmental security groups and assign users to their respective groups.
- Provision accounts manually and automate bulk user creation from a CSV file.
- Prepare a Windows 11 client to join the on-premises Active Directory domain.
- Reset an account password and verify the password-change requirement on a client.
- Disable a departing user's account and review their security group membership.

## Tools and Technologies

| Tool | Purpose |
| --- | --- |
| Active Directory Domain Services (AD DS) | Centralised directory and identity management |
| Active Directory Users and Computers (ADUC) | OU, user and security group administration |
| Windows Server 2025 | Domain services and administration |
| Windows 11 Pro | Client-side connectivity and account testing |
| Windows PowerShell ISE and ActiveDirectory module | Bulk account creation, group assignment and verification |
| CSV | Structured employee account input |
| DNS | Domain name resolution |
| Oracle VirtualBox | Virtualised lab environment (server VM visible in evidence) |

## Lab Environment

| Component | Lab value |
| --- | --- |
| Active Directory domain | `opt.local` |
| Parent OU | `opt` |
| DNS server identified by lookup | `SERVER_1.opt.local` |
| Server IPv4 address | `192.168.1.10` |
| Server OS | Windows Server 2025 |
| Client OS | Windows 11 Pro |
| Departments | Finance, HR, IT Support, Management, Operations, Sales and Marketing |

All account names and usernames in this project are fictional identities created for lab practice. The domain and server address belong to the test environment.

The domain was already available for the documented activities. The lab uses Windows Server 2025 and Windows 11 Pro. Domain controller installation and the Windows Server edition are not documented.

## Server Administration and Design Decisions

| Administrative element | Why it matters in this lab |
| --- | --- |
| Active Directory domain | Provides a central directory for identities and computer accounts, rather than managing each workstation's local accounts independently. |
| Organisational units | Separate directory objects by department and object type, providing a foundation for delegated administration and targeted Group Policy. Neither delegation nor Group Policy deployment was tested in this project. |
| Security groups | Represent department membership independently of OU placement and provide a basis for assigning permissions to resources. Resource permissions were outside this lab's scope. |
| DNS | Enables clients to discover domain services by name. IP reachability alone is not sufficient to establish that a domain can be located reliably. |
| PowerShell automation | Applies a consistent account provisioning process to a structured dataset, with checks for existing users, destination OUs and security groups. |
| User account lifecycle | Combines provisioning, password management and account disabling to manage access from onboarding through departure. |

## Implementation and Documentation

Each guide describes the work performed, provides the associated screenshot evidence and distinguishes completed checks from results that have not been directly captured.

| Stage | Activities | Guide |
| --- | --- | --- |
| 1. Organisation and onboarding | Departmental OUs, security groups, manual account creation and CSV-based provisioning | [OU, group and user management](docs/01-organisation-and-onboarding.md) |
| 2. Computer management | Connectivity testing, DNS configuration and domain-join workflow | [Joining a Windows 11 client to the domain](docs/02-domain-join.md) |
| 3. Password management | Administrative reset and client-side password change | [Resetting a user password](docs/03-password-reset.md) |
| 4. Offboarding | Account disabling, password reset and group membership review | [Employee offboarding](docs/04-offboarding.md) |

## Screenshots and Evidence

The detailed guides contain screenshots captured during the lab. For example, the following screenshot shows the departmental OU structure created within the domain.

![Departmental organisational units in Active Directory Users and Computers](images/organisation-and-onboarding/02-department-ou-list.png)

The following PowerShell output records the account counts grouped by the Department attribute.

![PowerShell output showing user counts for each department and a blank Department category](images/organisation-and-onboarding/14-department-count-validation.png)

## Results and Validation

| Activity | Observed evidence |
| --- | --- |
| Departmental organisation | Six department OUs and a dedicated security-group OU; Users and Computers sub-OUs are visible for selected departments. |
| Manual onboarding | Five accounts are visible in the IT Support security group's Members tab. |
| Bulk onboarding | 45 CSV records; the directory query shows matching counts across the five automated departments. Five additional accounts have an empty Department attribute. |
| Group allocation | Eight Finance group members are visible, matching the Finance count in the CSV. IT Support membership is also shown. |
| Client connectivity | Four ping replies with 0% packet loss. DNS lookup returned the expected server IP after two timeouts. |
| Domain joining | Domain name entry is captured. The join completion and post-restart membership are not directly shown. |
| Password reset | ADUC confirms the reset; Windows 11 prompts for a password change and confirms it was changed. |
| Offboarding | ADUC confirms account disabling and password reset. Group removal was reported in the lab notes; the supplied screenshot shows the member selected before removal, not the final group membership. |

The directory count is a point-in-time snapshot, not proof of every account's individual group membership or access rights. Full post-change sign-in and group-removal checks were not captured.

## Challenges and Solutions

The DNS lookup displayed two timeout messages before returning the correct address. This establishes that a response was eventually obtained, but the underlying cause and whether the timeouts were resolved are not documented. No unsupported troubleshooting outcome is claimed.

## Lessons Learnt and Next Steps

- Departmental OUs provide an organised structure for directory administration, while security groups provide a separate mechanism for managing membership and access.
- CSV-driven provisioning can reduce repetitive account-creation work. Validation should cover user attributes, OU placement and group membership, rather than relying solely on a script's completion message.
- A client can reach a server by IP without necessarily having reliable DNS resolution; both checks matter when preparing domain-join operations.
- Account disabling and group membership removal serve different purposes during offboarding. Each change should have its own verification evidence.
- Future improvements include documenting the final domain-join state, recording before-and-after group membership and using unique temporary credentials per account rather than a single shared temporary password.

## Project Files

- [PowerShell provisioning script](scripts/Create-Employees.ps1) — original lab script.
- [Employee CSV](data/employees.csv) — original account input file.
- [Detailed documentation](docs/) — evidence-based workflow guides.
- [Screenshots](images/) — copied screenshots, renamed by activity.

The provisioning script is specific to the lab's domain and OU configuration; see the [script notes](docs/01-organisation-and-onboarding.md#script-and-data-notes) before running it.