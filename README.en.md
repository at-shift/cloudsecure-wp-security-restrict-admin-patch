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

This patch fixes these problems by adding **login-based allowing that depends on WordPress roles** and **registration of multiple always-allowed IP addresses**.

## New settings

Note: the plugin's admin screens are available in Japanese only. In the screenshot below, the English text in blue italics is a translation added for this README; it does not appear in the plugin.

![The Admin Page Access Restriction settings screen after applying the patch, with English translations added](docs/images/settings-en.png)

| Setting | Description |
|---|---|
| Roles to allow automatically | Choose which roles get their IP address allowed when they log in. Both standard WordPress roles and roles added by other plugins are listed. Logins by roles that are not selected do not rewrite `.htaccess`. The default for new installs is Administrator only. |
| Allowed IP addresses | Register multiple IP addresses (IPv4 / IPv6, one per line) that are always allowed, regardless of login history. You can add a note after `#`, as in `203.0.113.10 # Office`. |
| Last login list | Shows the last login time and user name for each registered IP address. IP addresses with no login for 90 days or more since they were registered (or last logged in) are marked as candidates for removal. |

You can also configure these with WP-CLI:

```bash
wp cldsec-wp-security enable restrict-admin-page --ips="203.0.113.10,198.51.100.20" --roles="administrator,editor"
```

### Notes

- IP ranges (such as `192.168.0.0/24`) are not supported. Only single IP addresses can be registered.
- Until you save the settings after applying the patch, all roles are allowed, as in the official version. After you save once, only the selected roles are allowed.
- Saving the settings rebuilds the allow list. Other administrators may need to log in again.
- Last logins are recorded only from the time the patch is applied.

## Usage

You need macOS or Linux with `curl`, `unzip`, `zip`, and `patch`.

```bash
git clone https://github.com/at-shift/cloudsecure-wp-security-restrict-admin-patch.git
cd cloudsecure-wp-security-restrict-admin-patch
./build.sh
```

This creates `dist/cloudsecure-wp-security-<version>-multi-ip.zip`. In the WordPress admin, go to Plugins > Add New > Upload Plugin, upload the zip, and replace the existing plugin.

The script downloads the official version from wordpress.org, applies the patches in `patches/`, and builds the zip. This repository does not contain the plugin itself.

## When the official plugin is updated

Updating the official plugin overwrites the changes made by this patch. Check whether the patch applies to the new version:

```bash
./build.sh 1.4.20
```

- If it succeeds, update the plugin with the new zip.
- If it reports that the patch does not apply, the official plugin has changed the affected files, and the patch needs to be updated.

The version the patch was tested with is listed in [TESTED_VERSION](TESTED_VERSION).

## License

GPL v2 or later, the same as CloudSecure WP Security. See [LICENSE.txt](LICENSE.txt).
