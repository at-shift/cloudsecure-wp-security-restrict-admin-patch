# CloudSecure WP Security: Admin Page Access Restriction Extension Patch

[日本語](README.md) | **English**

An **unofficial patch** that extends the "Admin Page Access Restriction" feature of the WordPress plugin [CloudSecure WP Security](https://wordpress.org/plugins/cloudsecure-wp-security/).

> [!IMPORTANT]
> This is an unofficial patch. It is not affiliated with the plugin's developer (CloudSecure / XServer Inc.).
> Please do not contact the developer about it. Use it at your own risk.

## Background

In the official version, the "Admin Page Access Restriction" feature can return a 404 error when you open the admin area, even after you have logged in.

The feature allows access to `/wp-admin/` only from IP addresses that logged in successfully, and only for 24 hours. Each time anyone logs in, the allow list (in `.htaccess`) is rebuilt, and any IP address that has not logged in within the last 24 hours is removed. The design assumes a single user in a single environment. It does not account for sites managed by several users or from several places (for example, a web agency and its client, or home and office).

As a result:

- If the site builder has not logged in for more than 24 hours and the client logs in, the builder's IP address is dropped from the allow list. The admin area then suddenly returns 404, even though the builder is still logged in.
- On membership sites, a member (subscriber) logging in also gets their IP address allowed, and also triggers a rebuild of the allow list.
- There is no way to register IP addresses that should always be allowed.
- If you are locked out by the 404 and delete the plugin over FTP, the restriction stays in `.htaccess`, and the 404 does not go away.

This patch fixes these problems by adding **login-based allowing that depends on WordPress roles** and **registration of multiple always-allowed IP addresses**, and by making **the restriction turn off automatically when the plugin is removed**.

See [Common problems and causes](#common-problems-and-causes) for each symptom, its cause, and how to fix it.

## New settings

Note: the plugin's admin screens are available in Japanese only. In the screenshot below, the English text in blue italics is a translation added for this README; it does not appear in the plugin.

![The Admin Page Access Restriction settings screen after applying the patch, with English translations added](docs/images/settings-en.png)

| Setting | Description |
|---|---|
| Roles to allow automatically | Choose which roles get their IP address allowed when they log in. Both standard WordPress roles and roles added by other plugins are listed. Logins by roles that are not selected do not rewrite `.htaccess`. The default for new installs is Administrator only. |
| Allowed IP addresses | Register multiple IP addresses (IPv4 / IPv6, one per line) that are always allowed, regardless of login history. You can add a note after `#`, as in `203.0.113.10 # Office`. |
| Last login list | Shows the last login time and user name for each registered IP address. IP addresses with no login for 90 days or more since they were registered (or last logged in) are marked as candidates for removal. |
| Automatic release when the plugin is removed (no setup needed) | The `.htaccess` restriction applies only while the plugin's main file exists. Deleting or renaming the plugin folder over FTP lifts the restriction without editing `.htaccess`. |

You can also configure these with WP-CLI:

```bash
wp cldsec-wp-security enable restrict-admin-page --ips="203.0.113.10,198.51.100.20" --roles="administrator,editor"
```

### Notes

- IP ranges (such as `192.168.0.0/24`) are not supported. Only single IP addresses can be registered.
- Until you save the settings after applying the patch, all roles are allowed, as in the official version. After you save once, only the selected roles are allowed.
- Saving the settings rebuilds the allow list. Other administrators may need to log in again.
- Last logins are recorded only from the time the patch is applied.

### How strict each setup is

| Strictness | Setup | Client IP addresses that can reach the admin area |
|---|---|---|
| 1 (strictest) | Allowed IP addresses only (no roles checked) | Only registered IP addresses |
| 2 | Allowed IP addresses + Administrator only | Registered IP addresses + IP addresses in the record of administrators' logins over the last 24 hours |
| 3 | Allowed IP addresses + several roles | Registered IP addresses + IP addresses in the record of logins by users in checked roles over the last 24 hours |
| Reference | Official version | Every IP address in the record of anyone's logins over the last 24 hours |

Access is allowed per individual IP address. Even for the same company or person, a different office or connection (office and home, fiber and mobile data, and so on) has a different IP address, so only the IP addresses that logged in (or were registered) are allowed.

The more roles you check, the more people can get in just by logging in, so the setup becomes less strict.

- **With setup 1, if your own IP address changes, you are locked out too.** Logging in again does not help. Rename the plugin folder over FTP to lift the restriction ([see here](#the-admin-area-stays-404-after-deleting-the-plugin)), and register your new IP address in the settings before renaming the folder back.
- The IP address of whoever saves the settings is allowed for 24 hours after saving, even if it is not registered, so that you are not locked out right after saving.
- In every setup, only `/wp-admin/` is restricted. Brute-force attacks on the login page are not blocked, so combine this with two-factor authentication, a custom login URL, and [attack IP blocking](#using-with-attack-ip-blocking).

## Usage

### Without the terminal

A zip with the patch already applied is available on the [Releases](https://github.com/at-shift/cloudsecure-wp-security-restrict-admin-patch/releases/latest) page. Download it and upload it to WordPress.

1. Open the [latest release](https://github.com/at-shift/cloudsecure-wp-security-restrict-admin-patch/releases/latest).
2. Check the plugin version in the release title. Do not install it if it is for an older version than the CloudSecure WP Security installed on your site, because that would downgrade the plugin.
3. Under "Assets", click `cloudsecure-wp-security-<version>-multi-ip.zip` to download it. "Source code" is not the plugin, so do not use it.
4. In the WordPress admin, go to Plugins > Add New Plugin and click "Upload Plugin" at the top.
5. Choose the downloaded zip and click "Install Now".
6. If WordPress says the plugin is already installed, click "Replace current with uploaded".
7. Open CloudSecure WP Security > 管理画面アクセス制限 (Admin Page Access Restriction), set the roles and allowed IP addresses, and save.

> [!TIP]
> Safari on a Mac may unzip downloads automatically, leaving a folder instead of a zip. If that happens, turn off "Open 'safe' files after downloading" in Safari > Settings > General and download again, or use another browser such as Chrome.

> [!WARNING]
> Before you start, make sure you can access your site's files with FTP or your host's file manager. If you ever get locked out of the admin area, see [The admin area stays 404 after deleting the plugin](#the-admin-area-stays-404-after-deleting-the-plugin).

### With the terminal

You need macOS or Linux with `curl`, `unzip`, `zip`, and `patch`.

```bash
git clone https://github.com/at-shift/cloudsecure-wp-security-restrict-admin-patch.git
cd cloudsecure-wp-security-restrict-admin-patch
./build.sh
```

This creates `dist/cloudsecure-wp-security-<version>-multi-ip.zip`. Upload it as in steps 4 to 7 above.

The script downloads the official version from wordpress.org, applies the patches in `patches/`, and builds the zip.

## When the official plugin is updated

Updating the official plugin overwrites the changes made by this patch.

**Without the terminal**: After updating to the official version in WordPress, check [Releases](https://github.com/at-shift/cloudsecure-wp-security-restrict-admin-patch/releases) for a zip for that version and upload it again as above. Until one is available, the added settings (roles and allowed IP addresses) have no effect, and the plugin behaves like the official version.

**With the terminal**: Check whether the patch applies to the new version:

```bash
./build.sh 1.4.20
```

- If it succeeds, update the plugin with the new zip.
- If it reports that the patch does not apply, the official plugin has changed the affected files, and the patch needs to be updated.

The version the patch was tested with is listed in [TESTED_VERSION](TESTED_VERSION).

## Using with attack IP blocking

This patch (and the "Admin Page Access Restriction" feature) limits which IP addresses can reach `/wp-admin/`. It does not block attacking IP addresses from the whole site.

To block attacking IP addresses, we recommend using [atshift IP Blocker](https://wordpress.org/plugins/atshift-ip-blocker/) together with this patch.

- It reads CloudSecure WP Security's logs (log reading is off by default) and lists IP addresses with repeated records in a short time as candidates.
- It blocks only the IP addresses an administrator reviews and selects, using `.htaccess`. It never blocks automatically.
- It has a backup download of the current `.htaccess`, a preview of the changes, and a rollback if the site stops responding after a change.

Each plugin rewrites only its own section of `.htaccess` (this patch uses `# BEGIN restrict_admin_page` to `# END restrict_admin_page`). Check the requirements of atshift IP Blocker (such as Apache 2.4 and a single-site install) on its plugin page. Before using them together, it is a good idea to test on a staging site first.

## Common problems and causes

These are problems that occur when "Admin Page Access Restriction" is enabled in the official CloudSecure WP Security, with their causes and fixes. Under "With this patch", each item explains how the patch changes the behavior.

The feature allows access to `/wp-admin/` only from IP addresses that have logged in successfully, and returns a 404 error to everyone else. The allow list is written to `.htaccess` between `# BEGIN restrict_admin_page` and `# END restrict_admin_page`, and Apache (mod_rewrite) handles it directly. Blocked requests are internally rewritten to the URL `cloudsecurewp_404`. Almost all of the problems below come from this design.

### The admin area (/wp-admin/) suddenly returns 404 Not Found even though you are logged in

**Cause**: Each time anyone logs in, the allow list in `.htaccess` is rebuilt, and any IP address that has not logged in within the last 24 hours is removed. If you stay logged in for more than 24 hours and someone else (a client or another administrator) then logs in, your IP address is removed, and the admin area returns 404 even though you are still logged in. The feature is designed for a single user in a single environment.

**Fix**: Log in again from the login page (`wp-login.php`, or the URL you set with the plugin's login URL change feature). Logging in allows your IP address again.

**With this patch**: IP addresses registered as allowed IP addresses are never removed, no matter who logs in. Logins by roles not selected in "Roles to allow automatically" do not rebuild the allow list.

### Opening a bookmarked /wp-admin/ shows a 404 instead of the login page

**Cause**: Normally, WordPress redirects you to the login page when you open `/wp-admin/` without being logged in. With this feature on, requests from IP addresses that are not allowed get a 404 from `.htaccess` before they reach WordPress, so the redirect never happens.

**Fix**: Bookmark the login page (`wp-login.php`, or your custom login URL) instead of `/wp-admin/`.

**With this patch**: Registered IP addresses can open `/wp-admin/` even when not logged in, so they are redirected to the login page as usual.

### The admin area stays 404 after deleting the plugin

**Cause**: The `.htaccess` restriction is removed only when you deactivate the plugin from the WordPress admin. If you are locked out by the 404 and delete or rename the plugin folder over FTP or a file manager instead, the cleanup never runs. The section from `# BEGIN restrict_admin_page` to `# END restrict_admin_page` stays in `.htaccess`, and the 404 continues.

**Fix**: Open the `.htaccess` file in your site's root over FTP, delete everything from `# BEGIN restrict_admin_page` to `# END restrict_admin_page`, and save it. Back up `.htaccess` before editing it.

**With this patch**: The restriction has an extra condition: it applies only while the plugin's main file exists. Deleting or renaming the plugin folder over FTP is enough to lift the restriction, with no need to edit `.htaccess`. Renaming the folder back turns the restriction on again. This condition is written to `.htaccess` the next time the allow list is rebuilt after applying the patch (when the settings are saved, or when a user in a selected role logs in). Restrictions written before the patch was applied do not have it, so use the fix above in that case.

### On a membership site, members get access to the admin area just by logging in

**Cause**: The feature does not look at the user's role. Every IP address that logs in successfully is allowed. When a member (such as a subscriber) logs in, their IP address can reach `/wp-admin/`, and the allow list is rebuilt, which can also remove administrators' IP addresses.

**With this patch**: Only logins by roles selected in "Roles to allow automatically" are allowed (Administrator only by default). Logins by other roles do not rewrite `.htaccess`.

### The admin area suddenly returns 404 while you are working (mobile data, tethering, switching networks)

**Cause**: Access is allowed per IP address. If your IP address changes while you are working, the new address is not allowed, so you get a 404 even though you are logged in.

**Fix**: Log in again from the login page.

**With this patch**: Registering an IP address does not help on connections whose IP address changes. Register fixed IP addresses, or addresses that rarely change (such as fiber connections at home or the office).

## License

GPL v2 or later, the same as CloudSecure WP Security. See [LICENSE.txt](LICENSE.txt).
