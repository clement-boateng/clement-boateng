[← Back to project](../README.md) | [IT Support Portfolio](../../../README.md)

# Organisational Units, Security Groups and User Onboarding

## 1. Create departmental organisational units

In ADUC, I created departmental OUs within the parent OU, `opt`, in the `opt.local` domain. The six departments were Finance, HR, IT Support, Management, Operations, and Sales and Marketing.

I created the departmental structure using **New > Organizational Unit**. The Management OU creation dialogue shows that protection against accidental deletion was selected for that object.

![Creating the Management OU with accidental deletion protection selected](../images/organisation-and-onboarding/01-create-management-ou.png)

*Creating the Management OU.*

![Six departmental OUs listed under the opt parent OU](../images/organisation-and-onboarding/02-department-ou-list.png)

*Departmental OUs in ADUC.*

I then created separate Users and Computers sub-OUs to organise each department's account and computer objects. The screenshot shows these sub-OUs expanded for HR, IT Support and Management; the lab notes describe the same structure for the departments more generally.

![Users and Computers sub-OUs visible beneath selected departments](../images/organisation-and-onboarding/03-users-and-computers-sub-ous.png)

*Separating users and computers within the department hierarchy.*

## 2. Create departmental security groups

I created the security groups under a dedicated `Security Group` OU, separate from the departmental user containers. The Management group creation dialogue shows the Global scope and Security type selected.

![New Management_SG group with Global scope and Security type selected](../images/organisation-and-onboarding/04-create-management-security-group.png)

*Creating the Management security group.*

![Security Group OU containing six departmental security groups](../images/organisation-and-onboarding/05-department-security-groups.png)

*The six departmental groups listed in ADUC.*

The group names used in the provisioning script are:

| Department | Group |
| --- | --- |
| Management | `Management_SG` |
| HR | `HR_SG` |
| Finance | `Finance_SG` |
| Sales and Marketing | `Sales and Marketing_SG` |
| Operations | `Operational_SG` |
| IT Support | `IT Support` (manual group) |

Group membership was used to organise users by department. Unlike OU placement, security group membership can be used when assigning access to resources. Permission assignments to specific files, applications or other resources were not part of the supplied evidence.

## 3. Manually create IT Support accounts

I manually created users within the IT Support department's Users OU. The example below shows the new-user wizard, including the name and account logon fields.

![New user wizard in the IT Support Users OU](../images/organisation-and-onboarding/06-create-it-support-user.png)

*Entering the user details.*

I set a temporary password and selected **User must change password at next logon** before reviewing the new account details.

![Temporary password fields masked and change at next logon selected](../images/organisation-and-onboarding/07-set-temporary-password.png)

![New user summary confirming the logon and password change requirement](../images/organisation-and-onboarding/08-review-new-user.png)

*Setting the temporary password policy and reviewing the account before creation.*

Using the IT Support group's Properties > Members > Add dialogue, I selected the relevant users for group membership.

![Object picker showing a selected IT Support user](../images/organisation-and-onboarding/09-add-it-support-group-member.png)

![IT Support security group containing five user accounts](../images/organisation-and-onboarding/10-it-support-group-members.png)

*The IT Support group Members tab shows five accounts. A [second view](../images/organisation-and-onboarding/11-it-support-group-members-context.png) shows the same list within the ADUC hierarchy.*

## 4. Automate employee account provisioning

To avoid manually creating the remaining departmental accounts, I prepared a CSV containing 45 entries and used PowerShell ISE to execute the provisioning script.

The [employee CSV](../data/employees.csv) uses the following fields:

| Column | Description |
| --- | --- |
| FirstName | Given name |
| LastName | Family name |
| Username | Account logon identifier |
| Department | Department used for OU and group mapping |

The [PowerShell script](../scripts/Create-Employees.ps1) imports the ActiveDirectory module, reads the CSV and asks for a temporary password using `Read-Host -AsSecureString`. For each employee it:

1. Constructs the department's Users OU distinguished name and determines the target security group.
2. Looks up the group and verifies that the target OU exists.
3. Checks whether the username already exists.
4. Creates and enables a new account when it does not exist, with the Department attribute set and a password change required at next sign-in.
5. Adds the account to the mapped group and outputs a success, existing-user or error message as appropriate.

![PowerShell ISE console showing the beginning of bulk provisioning output](../images/organisation-and-onboarding/12-bulk-import-start.png)

*Bulk provisioning output for Management, HR and Finance.*

![PowerShell ISE console showing successful Operations entries and completion message](../images/organisation-and-onboarding/13-bulk-import-completion.png)

*The end of the captured execution output. The completion message does not establish that every individual record succeeded.*

## 5. Validate the results

I used the following query to group users within the parent OU by their Department attribute.

```powershell
Get-ADUser -Filter * `
    -SearchBase "OU=opt,DC=opt,DC=local" `
    -Properties Department |
    Group-Object Department |
    Select-Object Name, Count
```

![PowerShell output listing six department attribute categories and counts](../images/organisation-and-onboarding/14-department-count-validation.png)

| Department attribute | CSV records | AD query count |
| --- | ---: | ---: |
| Management | 5 | 5 |
| HR | 5 | 5 |
| Finance | 8 | 8 |
| Sales and Marketing | 12 | 12 |
| Operations | 15 | 15 |
| Empty | Not applicable | 5 |
| **Total** | **45** | **50** |

The five automated departments match the CSV counts. Five users in the directory query have an empty Department attribute. This is consistent with the five manually managed IT Support accounts, although the query itself does not identify those users by name.

I also inspected Finance group membership in ADUC. The Members tab shows eight Finance accounts located in the Finance Users OU, matching the Finance count.

![Finance_SG Members tab listing eight Finance users](../images/organisation-and-onboarding/15-finance-group-members.png)

*Sample group-membership validation. Equivalent individual membership checks for the other automated departments are not captured.*

## Script and data notes

The supplied script and CSV are retained unchanged as lab artefacts. To reproduce the original lab setup, the script expects `C:\Scripts\employees.csv`, an available ActiveDirectory module, permissions to create users and modify group membership, and the exact domain, OUs and security groups defined inside the script.

For use in a different test environment, review the hard-coded paths, domain suffix and group mapping before execution. The script performs real directory changes; it should only be executed with authorisation in a suitable lab. It uses one prompted temporary password for newly created users in the run and requires changing it at next logon. For production use, per-user temporary passwords and more extensive input validation and reporting would be preferable.

The archived script is provided as evidence of the lab, not as a general-purpose provisioning solution.