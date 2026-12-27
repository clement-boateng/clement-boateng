[← Back to project](../README.md) | [IT Support Portfolio](../../../README.md)

# Employee Offboarding

This task simulates removing access for a departing member of the IT Support department while retaining the account object in the directory.

## 1. Disable the account

In ADUC, I navigated to the IT Support Users OU, selected the departing user's account and chose **Disable Account**.

![ADUC context menu displaying Disable Account for the selected user](../images/offboarding/01-select-disable-account.png)

Active Directory confirmed that the account had been disabled.

![Active Directory dialogue confirming the user object was disabled](../images/offboarding/02-account-disabled-confirmation.png)

Disabling the account prevents normal new authentication while retaining its directory record for administrative or audit purposes. It should not be treated as proof that all existing sessions or application access have been terminated.

## 2. Reset the departing user's password

I reset the account's password as an additional safeguard against reuse of the user's previous password if the account is later re-enabled.

![Active Directory dialogue confirming the offboarding password reset](../images/offboarding/03-offboarding-password-reset-confirmation.png)

*AD DS confirmed that the password was changed.*

## 3. Review and remove security group membership

I opened the IT Support group's Properties > Members tab and selected the departing user for removal. My lab notes record removing the user from the security group.

![IT Support group Members tab showing the disabled user selected and the Remove button available](../images/offboarding/04-select-group-member-for-removal.png)

*The screenshot shows the member selected before removal; it does not show the final membership list.*

## Results and validation

| Control | Evidence |
| --- | --- |
| Account disabled | Confirmed by AD DS dialogue |
| Password reset | Confirmed by AD DS dialogue |
| IT Support group membership removed | Reported in lab notes; post-removal screenshot not supplied |
| Denied sign-in and session revocation | Not tested or evidenced in the supplied materials |

A final Members tab screenshot or a read-only membership query showing the user no longer in the group would complete the removal evidence. A controlled sign-in test would separately validate account disabling from the client perspective.