[← Back to project](../README.md) | [IT Support Portfolio](../../../README.md)

# Resetting a User Password

This task simulates an IT support password-reset request and verifies that the user can change the temporary password from a Windows 11 client.

## 1. Reset the password in Active Directory

In ADUC, I selected an IT Support user, opened **Reset Password**, entered and confirmed a temporary password, and selected **User must change password at next logon**.

![ADUC Reset Password dialogue showing masked passwords and the change at next logon option](../images/password-reset/01-reset-password-options.png)

*The account was shown as unlocked at the time of the reset. The unlock option was not selected.*

AD DS confirmed that the user's password had been changed.

![Active Directory confirmation of the password reset](../images/password-reset/02-password-reset-confirmation.png)

## 2. Verify the password change on Windows 11

I moved to the Windows 11 client and attempted to sign in as the user with the temporary password. The client displayed the requirement to change the password before signing in.

![Windows sign-in requiring the user to change their password](../images/password-reset/03-client-password-change-required.png)

The client then confirmed that the user's password had been changed.

![Windows sign-in screen confirming the password was changed](../images/password-reset/04-client-password-change-confirmation.png)

## Results and validation

The administrative reset, enforced password change and successful client-side password change are evidenced. A separate screenshot of the signed-in desktop was not supplied, so full desktop sign-in is not independently verified.