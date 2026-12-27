[← Back to IT Support Portfolio](../../README.md)

# Active Directory User and Computer Management

## Overview

I used Windows Server 2025 and a Windows 11 Pro client to practise Active Directory administration in a virtual lab, simulating the management of users and computers across six departments. The project covers directory organisation, employee onboarding, PowerShell automation, domain-join configuration, password management and employee offboarding.

## Lab Environment and Technologies

| Component | Configuration |
| --- | --- |
| Server | Windows Server 2025 |
| Client | Windows 11 Pro |
| Domain | `opt.local` |
| Domain server / DNS | `SERVER_1.opt.local` — `192.168.1.10` |
| Parent organisational unit | `opt` |
| Virtualisation | Oracle VirtualBox |
| Administration tools | Active Directory Users and Computers (ADUC), PowerShell ISE, ActiveDirectory module |

The domain was already available for these activities. All names and usernames are fictional lab identities.

## Implementation

### 1. Creating Organisational Units (OUs)

I created six departmental OUs under the `opt` parent OU: Finance, HR, IT Support, Management, Operations, and Sales and Marketing.

OUs help organise directory objects, simplify administration and provide a structure for applying targeted Group Policies. The Management OU was created with protection against accidental deletion selected.

![Creating the Management OU in Active Directory](images/organisation-and-onboarding/01-create-management-ou.png)

![Six departmental organisational units in ADUC](images/organisation-and-onboarding/02-department-ou-list.png)

I also created separate **Users** and **Computers** sub-OUs to manage each object type independently. The screenshot shows the expanded structure for HR, IT Support and Management.

![Users and Computers sub-OUs beneath department OUs](images/organisation-and-onboarding/03-users-and-computers-sub-ous.png)

### 2. Creating Security Groups

I created departmental security groups within a dedicated `Security Group` OU. The Management group was created with Global scope and Security type.

Unlike OUs, which organise directory objects, security groups can be used to assign permissions to users collectively rather than individually. This provides a foundation for managing access based on departmental roles.

![Creating the Management global security group](images/organisation-and-onboarding/04-create-management-security-group.png)

![Departmental security groups listed in ADUC](images/organisation-and-onboarding/05-department-security-groups.png)

### 3. Manually Creating User Accounts

I manually created the IT Support accounts in their department's Users OU. Each new account was configured with its own logon name and a temporary password, with **User must change password at next logon** enabled.

This allows the administrator to initialise an account while requiring the user to set their own password at first sign-in.

![New user wizard for an IT Support account](images/organisation-and-onboarding/06-create-it-support-user.png)

![Temporary password and required password change at first logon](images/organisation-and-onboarding/07-set-temporary-password.png)

I then added the users to the IT Support security group. The Members tab confirms that five accounts were assigned to the group.

![Five IT Support accounts in the security group's Members tab](images/organisation-and-onboarding/10-it-support-group-members.png)

### 4. Automating User Provisioning with PowerShell

After creating the IT Support accounts manually, I used PowerShell to automate provisioning for the other five departments. Creating 45 accounts individually would involve repetitive administrative work and increase the likelihood of inconsistent account details.

I prepared a CSV containing each employee's first name, last name, username and department.

- [View the PowerShell script](scripts/Create-Employees.ps1)
- [View the employee CSV](data/employees.csv)

The script uses the ActiveDirectory module to:

- Read the employee records and map each department to its corresponding OU and security group.
- Verify that the target OU and group exist.
- Check whether the username already exists before creating an account.
- Create the account, set its department and require a password change at first logon.
- Add the account to the appropriate group and report success or errors.

![PowerShell ISE showing automated user creation and group assignment](images/organisation-and-onboarding/12-bulk-import-start.png)

![PowerShell console showing the end of employee provisioning](images/organisation-and-onboarding/13-bulk-import-completion.png)

#### Validating the automated import

I queried Active Directory to compare the number of users in each department against the CSV:

```powershell
Get-ADUser -Filter * -SearchBase "OU=opt,DC=opt,DC=local" -Properties Department |
    Group-Object Department |
    Select-Object Name, Count
```

![PowerShell output grouping Active Directory users by department](images/organisation-and-onboarding/14-department-count-validation.png)

| Department | CSV records | Directory count |
| --- | ---: | ---: |
| Management | 5 | 5 |
| HR | 5 | 5 |
| Finance | 8 | 8 |
| Sales and Marketing | 12 | 12 |
| Operations | 15 | 15 |
| Blank Department attribute | — | 5 |
| **Total** | **45** | **50** |

The five automated department counts matched the CSV. The directory query also returned five accounts without a Department attribute, consistent with the five manually managed IT Support users, although the query did not identify them individually.

I additionally verified the Finance security group, which contained eight users from the Finance Users OU.

![Eight Finance users listed in Finance_SG](images/organisation-and-onboarding/15-finance-group-members.png)

The script used a single prompted temporary password for the bulk operation; in a production implementation, unique temporary credentials for each account would be preferable.

### 5. Joining a Windows 11 Computer to the Domain

Domain joining enables a Windows computer to participate in centralised identity and computer management instead of relying solely on local accounts.

**Checking network connectivity**

Before starting, I checked that the Windows 11 Pro client could reach the server using `ping 192.168.1.10`. All four packets received replies with 0% packet loss.

![Successful ping from Windows 11 to the server](images/domain-join/01-server-connectivity.png)

**Configuring DNS**

I configured the server's IP address as the client's preferred DNS server, leaving automatic IP address assignment enabled. Active Directory relies on DNS for domain controller and service discovery, so network reachability by IP alone is insufficient.

![Windows client IPv4 DNS configuration](images/domain-join/02-configure-client-dns.png)

I used `nslookup opt.local` to test domain name resolution. The lookup returned the correct IP address after two timeouts; their cause and resolution were not documented.

![DNS lookup showing the domain address and earlier timeouts](images/domain-join/03-domain-dns-lookup.png)

**Initiating the domain join**

From **Settings > Accounts > Access work or school > Connect**, I selected the local Active Directory domain option and entered `opt.local`.

![Selecting the option to join a local Active Directory domain](images/domain-join/05-select-local-active-directory.png)

![Entering opt.local in the domain join dialogue](images/domain-join/06-enter-domain-name.png)

The screenshots establish the connectivity checks, DNS configuration and initiation of the join. Final domain membership and the computer object in ADUC are not captured.

### 6. Resetting a User Password

To simulate an IT support password-reset request, I selected an IT Support user in ADUC, reset the password and enabled **User must change password at next logon**. This ensures the user's temporary password is changed before normal sign-in.

![Reset Password dialogue with password change required](images/password-reset/01-reset-password-options.png)

![Active Directory confirming the password reset](images/password-reset/02-password-reset-confirmation.png)

I then tested the account from the Windows 11 client. Windows required the user to change the password and subsequently confirmed the change.

![Windows sign-in requiring a password change](images/password-reset/03-client-password-change-required.png)

![Windows confirming that the user's password was changed](images/password-reset/04-client-password-change-confirmation.png)

This verified the administrative reset and client-side password change. A separate screenshot of the signed-in desktop was not captured.

### 7. Employee Offboarding

I simulated offboarding an IT Support employee by disabling the account, resetting its password and removing its departmental group membership.

**Disabling the account**

I disabled the account in ADUC to prevent new normal authentication while retaining its directory object for administrative purposes.

![Active Directory confirming the user's account was disabled](images/offboarding/02-account-disabled-confirmation.png)

**Resetting the password**

I also reset the account's password as a safeguard against reuse of the previous password if the account were later re-enabled.

![Active Directory confirming the offboarding password reset](images/offboarding/03-offboarding-password-reset-confirmation.png)

**Removing security group membership**

I selected the user in the IT Support group's Members tab to remove their departmental access. Group membership removal helps prevent privileges from remaining assigned to departed employees.

![Disabled user selected for removal from the IT Support group](images/offboarding/04-select-group-member-for-removal.png)

The account disablement and password reset were confirmed. Group removal was recorded in my lab notes; the screenshot shows the user selected before removal rather than the final membership list.

## Results and Validation

- Established six departmental OUs and six security groups.
- Five manually managed IT Support accounts were visible in their security group.
- The 45 automated employee records matched departmental user counts in Active Directory; the Finance group's eight members were also verified.
- Confirmed client-to-server reachability, domain DNS configuration, a successful password reset and enforced client-side password change.
- Confirmed account disabling and offboarding password reset.

The remaining validation evidence is a post-join domain membership check, final offboarding group membership, resolution of DNS timeouts and full desktop sign-in after a password change. Group Policy deployment, delegated administration and resource permission testing were outside this project's scope.

## Supporting Files

- [PowerShell provisioning script](scripts/Create-Employees.ps1)
- [Employee CSV](data/employees.csv)
- [All screenshots](images/)
- [Additional workflow notes and script requirements](docs/)
