# Hybrid triage: neo-lacros + AuraDE (Task 3, Steps 0–1)

Base: 17 neo-lacros patches (Chromium 160.0.8177.0). Add-ons: AuraDE
158.0.8115.0, rebased to 160. Overlap is judged by files and hunks, not by names.
Weston: out. Arch/pacman/branding: cros. NEO 0004/0010: cros (mandate).

| patch | origin | key files touched | class | covered-by-neolacros | reason | depends on |
|---|---|---|---|---|---|---|
| 0001-exo-wayland-protocols | neolacros | exo/wayland/{server,xdg_shell}.cc | base | - | xdg-activation/foreign/drag/icon, cursor-shape-v1, primary-selection | - |
| 0002-exo-text-input-v3-ime-v2 | neolacros | exo/wayland/{server,zwp_text_input_manager_v3}.cc | base | - | text-input-v3 + input-method-v2 in exo | - |
| 0003-ozone-drm-evdev-libseat | neolacros | drm_display_host_manager.*, input_device_opener_evdev.* | base | - | DRM master without privileges + VT via libseat | - |
| 0004-ash-arch-standalone-gn | neolacros | ash/BUILD_ash_standalone.gn, shell_ash_fdo_desktop.cc (new) | cros | - | port to distro-neutral GN (same effect: fdo_desktop, libseat, no sysroot) | - |
| 0005-ash-sni-tray-host | neolacros | tray/{sni_tray_host,imaged_tray_icon}.*, shell.* | base | - | SNI host for org.kde.StatusNotifierWatcher | - |
| 0006-ash-fd-notifications-host | neolacros | notification_center/freedesktop_notifications_host.* | base | - | org.freedesktop.Notifications server (with actions) | - |
| 0007-ash-xdg-app-publisher-shelf | neolacros | publishers/xdg_desktop_apps.*, app_window_crostini_tracker.cc | base | - | xdg publisher: .desktop to shelf/launcher | - |
| 0008-ash-shell-only-mode | neolacros | ash_switches.h, session_restore.cc, chrome_shelf_controller.cc | base | - | shell-only mode (no browser) | - |
| 0009-ash-kimpanel-host | neolacros | system/ime/kimpanel_host.*, shell.* | base | - | Kimpanel host for IME | - |
| 0010-ash-m160-arch-compile-fixes | neolacros | 26 files (0001–0009: BUILDs, shell, hosts, exo, ozone) | cros | - | same m160 fixes in a neutral version (typo, gfx/codec/menus deps) | base 0001–0009 |
| 0011-ash-drm-non-cros-display-egl | neolacros | display_{configurator,manager}.cc, drm_display_host_manager.cc | base | - | non-CrOS display + EGL on DRM | - |
| 0012-ash-kimpanel-dbus-drm-shell | neolacros | shell.cc, kimpanel_host.cc | base | - | kimpanel via D-Bus + DRM shell | 0009 |
| 0013-ash-ime-keyboard-drm-cursor | neolacros | input_method_configuration.cc, drm_{cursor,window_host}.cc | base | - | IME/keyboard + DRM cursor | - |
| 0014-ash-always-chromeos-runtime | neolacros | base/system/sys_info_chromeos.cc | base | - | forces the chromeos runtime outside CrOS | - |
| 0015-ash-runtime-checks-tolerant | neolacros | crashpad_linux.cc, mojo connection_helper.cc | base | - | tolerates missing CrOS daemons | - |
| 0016-ash-cros-dbus-tolerant | neolacros | chromeos/.../cros_dbus_service.cc | base | - | tolerates D-Bus without CrOS services | - |
| 0017-ash-eol-null-context | neolacros | eol/eol_notification.cc | base | - | null context in EOL notification | - |
| 0001-local-accounts-core | aurade | user_manager_impl.cc, user.h, drive/file_system_util.cc | complement | no | local accounts (flag → CROS_) | - |
| 0002-local-account-oobe | aurade | login/screens/{aura_local_account,user_creation}.*, wizard_controller.cc | complement | no | local-account OOBE screens (rename aura_→cros_) | 0001 |
| 0003-local-account-login-flow | aurade | chrome_login_performer.cc, existing_user_controller.cc, signin/* | complement | no | login without GAIA/OAuth | 0001, 0002 |
| 0004-session-lifecycle-generic-linux | aurade | user_session_manager.cc, session_manager_client.cc | complement | no | session without the CrOS session_manager (with T5 shim) | - |
| 0005-skip-device-checks | aurade | ash/shell.cc (:2100), devicetype.cc | complement | no (same file as NEO, hunks differ) | skips CrOS device checks | - |
| 0006-desktop-accelerators | aurade | accelerators.h, accelerator_configuration_provider.cc | complement | no | accelerators for a desktop keyboard | - |
| 0007-gradient-wallpaper | aurade | wallpaper_controller_impl.cc, wallpaper_view.cc | complement | no | gradient wallpaper without a Google server | - |
| 0008-ambient-local-backend | aurade | ambient_backend_controller_impl.* | complement | no | ambient with a local backend | - |
| 0009-misc-null-guards | aurade | desks/app_list/overview/capture (18 files) | complement | no (differs from NEO 0015/0017) | standalone null guards | - |
| 0010-geolocation-default | aurade | geolocation_privacy_switch_controller.cc | complement | no | geolocation default | - |
| 0011-login-shelf-active-user-init | aurade | chrome_shelf_controller.cc, main_extra_parts_ash.cc | complement | no (same file as NEO 0008, hunks differ) | shelf at login for the active user | 0001–0003 |
| 0012-terminal-native-exec | aurade | aurade_terminal/* (new), terminal_private_api.cc | complement | no | native terminal (rename dir) | - |
| 0013-files-local-linux-volumes | aurade | volume_manager.*, path_util.cc, volume_manager_types.ts | complement | no | Linux volumes (udisks2) in Files | - |
| 0014-files-archive-extraction | aurade | extract_io_task.{cc,h} | complement | no | archive extraction | 0013 |
| 0015-files-package-install-task | aurade | install_package_virtual_task.{cc,h} | cros | no | today only Arch .pkg.tar.*; extensions through a pluggable backend | helpers system-helper |
| 0016-ozone-wayland-drm-linux-host | aurade | drm_display_host_manager.cc (:371), wayland_screen.*, wl_compositor.* | complement | no (same file as NEO 0003, hunk differs) | DRM stale-delegate guard + nested host | - |
| 0017-google-web-integration | aurade | account_manager_ui_handler.cc, preinstalled_web_apps.cc | complement | no | web sign-in (avoids a GAIA dead end) | - |
| 0018-startup-cleanups-generic-linux | aurade | system_web_app_manager.cc, exo/server.cc (chown socket) | complement | no (same files as NEO 0001/0002, hunks differ) | startup cleanups without CrOS | - |
| 0019-metrics-local-state | aurade | per_user_state_manager_chromeos.cc, structured/* | complement | no | metrics in local state | - |
| 0020-tts-speech-dispatcher | aurade | tts_linux.cc, tts_platform_impl.cc | complement | no | TTS via speech-dispatcher | - |
| 0021-linux-apps-integration | aurade | crostini_apps.* (AuraDeHost+weston+pacman-db) | out | partial (0007) | duplicates 0007 by another route + nested weston + pacman-db | - |
| 0022-local-ai-manta-providers | aurade | manta/aurade_local_*_provider.* | out | no | local AI (anti-goal) | - |
| 0023-audio-pipewire-settings | aurade | pipewire_cras_audio_client.*, cros_audio_config.*, audio.ts | complement | no | PipeWire audio + settings (Chromium side) | helpers pipewire-cras |
| 0024-power-linux-host | aurade | shutdown_controller_impl.cc, power_button.cc | cros | no | today calls /usr/bin/systemctl; port to logind D-Bus | helpers |
| 0025-diagnostics-linux-hardware | aurade | diagnostics_ui/backend/*, resources/* | complement | no | diagnostics on Linux hardware | - |
| 0026-top-shelf-shell | aurade | shelf/* (35 files, 106 hunks) | out | no | optional top shelf, outside the MVP | - |
| 0027-display-scaling-settings | aurade | display_configuration_controller.cc, device_display_handler.cc | complement | no (same file as NEO 0011, hunks differ) | scaling/display; DROP weston.ini hunks on rebase | - |
| 0028-runtime-resources-linux | aurade | l10n_util.cc, resource_bundle.cc | complement | no | l10n/resource paths on Linux | - |
| 0029-local-ai-history-embeddings | aurade | aurade_local_passage_embedder.* | out | no | local AI (anti-goal) | - |
| 0030-accessibility-linux-tts | aurade | accessibility_controller.cc | complement | no | a11y with Linux TTS | 0020 |
| 0031-input-display-wayland-lifecycle | aurade | keyboard_capability.cc, event_rewriter_delegate_impl.cc, wayland_* | complement | no | keyboard/evdev + nested fixes; DROP weston.ini hunks | 0027 (dropped parts only) |
| 0032-desktop-host-bridge-integration | aurade | disk_mount_manager.cc (16), open_linux_task.*, private_api_mount.cc | complement | no | HostBridge Storage*/mounting (org.cros.*); DROP crostini hunks | helpers host-bridge |
| 0033-pacman-update-ui | aurade | update_engine_client.*, upgrade_detector_chromeos.cc | cros | no | → org.cros.HostBridge.Packages NotSupported (MVP stub) | helpers |
| 0034-runtime-and-ui-followups | aurade | disks, bluetooth, editor_menu, update_engine, history_embeddings | complement | no | generic guards; DROP history_embeddings + pacman unittest | 0023, 0027, 0031, 0032 |
| 0035-desktop-brand-palette | aurade | cros_ref_colors.json5, cros_gm3_typography.json5 | cros | no | palette/type (font_family_aurade_*) → Cros | - |
| 0036-local-account-action-guard | aurade | aura_local_account_screen.cc, user_creation_screen.cc | complement | no | guard for local-account actions | 0002 |
| 0037-desktop-notifications | aurade | desktop_notification_service.* (new) | out | yes (0006) | duplicate of NEO 0006 (org.fd.Notifications with actions) | - |
| 0038-shill-network-real-bus-linux | aurade | shill_clients.*, ash_dbus_helper.cc | complement | no | shill on the real bus | helpers shill-nm-adapter |
| 0039-files-empty-states-and-search | aurade | empty_folder_controller.ts | complement | no | Files: empty states/search | - |
| 0040-files-human-modification-times | aurade | file_metadata_formatter.ts | complement | no | readable dates | - |
| 0041-files-exact-byte-count | aurade | ui/file_table.ts | complement | no | exact byte count | - |
| 0042-files-selection-size | aurade | file_selection.ts, toolbar_controller.ts | complement | no | selection size | - |
| 0043-files-exact-timestamp | aurade | ui/file_table.ts | complement | no | exact timestamp | 0041 (same file) |
| 0044-files-copy-name | aurade | command_handler.ts, file_manager_commands.ts | complement | no | copy name | - |
| 0045-files-folder-item-count | aurade | toolbar_controller.ts | complement | no | item count | 0042 (same file) |
| 0046-files-space-in-full | aurade | gear_menu.ts | complement | no | space in menu | - |
| 0047-files-forty-two | aurade | toolbar_controller.ts | complement | no | toolbar detail | 0042, 0045 |
| 0048-files-rename-expectations | aurade | naming_controller.ts | complement | no | rename | - |
| 0049-files-copy-path | aurade | command_handler.ts, file_manager_commands.ts | complement | no | copy path | 0044 (same file) |
| 0050-files-paste-count | aurade | file_manager_commands.ts, file_transfer_controller.ts | complement | no | paste count | 0044, 0049 |
| 0051-files-aurade-palette | aurade | file_manager.css | cros | no | AuraDE → Cros palette (mandate) | - |
| 0052-files-no-blocking-stat | aurade | open_linux_virtual_task.{cc,h} | complement | no | stat off the UI thread | 0032 |
| 0053-files-type-icon-colour | aurade | file_types.css | complement | no | icon colors by type | - |
| 0054-files-status-bar | aurade | toolbar_controller.ts, file_manager.css | complement | no | status bar | 0042, 0045, 0047 |
| 0055-dbus-clients-fake-fallback | aurade | hermes_clients.cc, initialize_dbus_client.h | complement | no (differs from NEO 0015/0016) | fallback to fakes when daemons are missing | - |
| 0056-files-status-bar-free-space | aurade | toolbar_controller.ts | complement | no | free space in the bar | 0054 |
| 0057-files-free-space-detail-warning | aurade | toolbar_controller.ts | complement | no | free-space detail/warning | 0056 |
| 0058-bluetooth-justworks-host-bridge | aurade | aurade_bluetooth_service.* (new) | complement | no | BT JustWorks via bridge (rename) | helpers |
| 0059-files-remember-your-place | aurade | app_state_controller.ts | complement | no | remembers position | - |
| 0060-files-computer-shows-disks | aurade | aurade_devices_controller.ts (new) | complement | no | disks in Computer (rename) | 0013 |
| 0061-files-how-big-is-that-folder | aurade | aurade_folder_size.ts (new) | complement | no | folder size (rename) | - |
| 0062-files-what-this-folder-weighs | aurade | file_manager.ts, toolbar_controller.ts | complement | no | folder weight in toolbar | 0061, 0057 |
| 0063-files-folder-keeps-its-order | aurade | app_state_controller.ts | complement | no | persistent order | 0059 (same file) |
| 0064-files-menus-stop-promising-chromeos | aurade | command_handler.ts, file_manager_commands.ts | complement | no | menus that make no CrOS promises | 0044, 0049, 0050 |
| 0065-files-say-something-true | aurade | file_manager_strings.grdp | complement | no | true strings | - |
| 0066-files-duplicate | aurade | command_handler.ts | complement | no | duplicate file | 0064 |
| 0067-files-menu-reads-in-order | aurade | main.html | complement | no | menu order | - |
| 0068-files-sort-folders-by-weight | aurade | file_list_model.ts | complement | no | sort by size | - |
| 0069-files-undo-a-rename | aurade | file_manager.ts, naming_controller.ts | complement | no | undo rename | 0048 |
| 0070-files-type-to-jump | aurade | list_container.ts | complement | no | type-ahead | - |
| 0071-files-cut-file-stays-dimmed | aurade | aurade_cut_marks.ts (new) | complement | no | cut stays dimmed (rename) | - |
| 0072-files-escape-takes-back-cut | aurade | file_transfer_controller.ts | complement | no | ESC undoes cut | 0050, 0071 |
| 0073-files-bar-says-waiting | aurade | aurade_cut_marks.ts, toolbar_controller.ts | complement | no | bar shows pending | 0071, 0057 |
| 0074-files-up-one-folder | aurade | main_window_component.ts | complement | no | up restores position | - |
| 0075-files-refused-cut-says-so | aurade | aurade_cut_marks.ts, file_transfer_controller.ts | complement | no | refused cut shows a message | 0071, 0072 |
| 0076-files-a-shell-of-its-own | aurade | widgets/xf_tree_item.ts | complement | no | own tree | - |
| 0077-files-seam-and-local-loop | aurade | file_manager/aurade/{port,session,ui,tests}/* (15 new) | complement | no | redesign: port + mock + harness (rename; pkg.tar is only a fixture) | - |
| 0078-files-list-100k-rows | aurade | aurade/ui/file_list.ts (new) | complement | no | virtualized list | 0077 |
| 0079-files-empty-states-voice-tested | aurade | aurade/ui/copy.ts, file_list.ts | complement | no | empty states + tested voice | 0077, 0078 |
| 0080-files-sidebar-of-our-own | aurade | aurade/ui/sidebar.ts | complement | no | own sidebar | 0077 |
| 0081-files-window-talks-to-port | aurade | aurade/ui/{shell,places}.ts | complement | no | shell + places on top of the port | 0077–0080 |
| 0082-files-back-forward-sideways | aurade | aurade/ui/{history,path_bar,toolbar}.ts | complement | no | history/path/toolbar | 0081 |
| 0083-files-status-bar-quiet | aurade | aurade/ui/status_bar.ts | complement | no | redesign status bar | 0081, 0082 |
| 0084-files-real-backend-contract | aurade | aurade/adapter/chromeos_backend.ts | complement | no | real backend + contract | 0077 |
| 0085-files-adapter-finishes-port | aurade | chromeos_backend.ts, platform.ts | complement | no | adapter completes the port | 0084 |
| 0086-files-adapter-meets-machine | aurade | chromeos_backend.ts + probe | complement | no | adapter on the machine | 0085 |
| 0087-files-contract-runs-on-machine | aurade | chromeos_platform.ts | complement | no | contract on the hardware | 0086 |
| 0088-files-redesign-becomes-window | aurade | aurade/app/mount.ts + 33 files | complement | no | redesign becomes the window | 0077–0087 |
| 0089-files-window-may-reach-service | aurade | file_manager_ui.cc (loopback CSP) | complement | no | loopback CSP; T5 decides (auradefs?) | 0088 |
| 0090-desktop-draws-without-gpu | aurade | exo_parts.cc, viz_process_transport_factory.cc | complement | no | draws without GPU | - |
| 0091-gpu-failing-ends-in-software | aurade | gpu_data_manager_impl_private.cc | complement | no | software fallback | 0090 |
| 0092-exo-refuses-windows | aurade | components/exo/display.cc | complement | no | refuses windows without a buffer | - |
| 0093-local-setup-without-google-prompts | aurade | user_creation.* (0002), core_oobe_handler.cc | complement | no | OOBE without Google prompts | 0002 |
| 0094-local-setup-skips-first-run | aurade | ai/gemini_intro, password_selection screens | complement | no | skips Google/AI first-run screens | 0002 |
| 0095-local-setup-no-waits-or-guest | aurade | locale/perks/categories screens | complement | no | OOBE without waits or guest | 0002 |
| 0096-about-and-wallpapers-on-arch | aurade | about_section.cc, os_about_page.ts, devicetype_utils.cc | cros | no | "pacman/Arch" → Cros + Cros wallpapers (mandate) | - |
| 0097-local-setup-shows-this-machine | aurade | aura_local_account.* (0002), display_size handlers | complement | no | OOBE shows the machine | 0002 |
| 0098-linux-apps-language-gpu-x11-toast | aurade | crostini_apps.cc (LaunchAuraDeHostApp) | out | partial (0007) | depends on 0021; DISPLAY/language become a gap for the cros/ port | 0021 |
| 0099-launcher-skips-hidden-folders | aurade | app_list_controller_impl.cc, file_search_provider.cc | complement | no | launcher skips hidden items + names the PC | - |
| 0100-linux-apps-follow-light-or-dark | aurade | crostini_apps.* (ApplyAuraDeHostColorScheme) | out | partial (0007) | depends on 0021 (RefreshAuraDeHostApps) | 0021 |
| 0101-linux-apps-show-xpm-icons | aurade | crostini_apps.cc (InstallAuraDeHostIcon) + BUILD.gn | out | partial (0007) | depends on 0021 (BUILD.gn differs from NEO 0007) | 0021 |
| 0102-exo-outputs-have-names | aurade | wayland_display_observer.*, wl_output.h | complement | no | named outputs (X11 stays up) | - |
| 0103-exo-frames-look-like-ash | aurade | shell_surface_base.cc | complement | no | exo frames = Ash windows | - |
| 0104-ash-answers-appearance-portal | aurade | desktop_appearance_service.* (new) | complement | no | answers the appearance portal | helpers portal |
| 0105-app-info-reads-like-linux-app | aurade | crostini_apps.* (pacman SIZE) + app-management UI | out | partial (0007) | depends on 0021 + reads pacman; UI tied to it | 0021 |
| 0106-shared-memory-bgrx | aurade | shared_memory_image_backing.cc | complement | no | BGRX format fix | - |
| 0107-linux-apps-uninstall-from-app-info | aurade | app_uninstall_dialog_view.cc, app_item.ts | out | partial (0007) | pacman uninstall confirmation | 0021, 0032 |
| 0108-ash-asks-password-polkit | aurade | polkit_agent_service.* (new) | complement | no | polkit agent (asks for password) | - |
| 0109-linux-apps-packages-change | aurade | crostini_apps.* (RunAuraDePacmanUninstall) | out | partial (0007) | pacman watcher | 0021, 0032 |
| 0110-linux-apps-open-usable-size | aurade | shell_surface_base.cc | complement | no | usable initial size | 0103 (same file) |
| 0111-linux-app-windows-take-focus | aurade | shell_surface_base.cc | complement | no | focus on open | 0103, 0110 |
| 0112-linux-app-windows-shelf-item | aurade | app_window_crostini_tracker.cc (PrimaryProfile) | complement | no (same file as NEO 0007, hunks differ) | shelf item via PrimaryProfile | - |
| 0113-kde-gtk-apps-desktop-colours | aurade | desktop_theme_exporter.* (new) + crostini env | complement | no | exports theme to GTK; DROP crostini hunks | 0104; 0021 (dropped) |
| 0114-aurade-files-folders-linux-apps | aurade | aurade_file_manager_service.* (new) | complement | no | Files service for folders (rename) | 0104 |
| 0115-linux-apps-choose-files | aurade | aurade_file_chooser_portal.* (new) | complement | no | chooser portal → Files (rename) | 0114 |
| 0116-preinstalled-web-apps-empty-icons | aurade | preinstalled_web_app_manager.cc | complement | no | icons for preinstalled web apps | 0017 (same area) |
| 0117-linux-apps-desktop-cursors | aurade | wp_cursor_shape.* (new), exo/server.cc | complement | partial (0001) | new manager; the cursor-shape-v1 include DUPLICATES NEO 0001 | - |
| 0118-linux-apps-badge-launcher-icons | aurade | crostini_apps.* (AuraDeLauncherEntryFilter) | out | partial (0007) | badges tied to publisher 0021 | 0021 |
| 0119-display-size-survives-scale | aurade | display_manager_util.cc | complement | no | size survives scaling | - |
| 0120-weston-input-config-stops-growing | aurade | fake_input_device_settings.cc (WestonInputConfig) | out | no | weston.ini input (no Weston in Cros) | 0031 |
| 0121-google-web-apps-logos-no-manifest | aurade | external_app_resolution_command.*, preinstalled_web_apps.cc | complement | no | logos without manifest | 0017, 0116 |
| 0122-every-monitor-own-display-scale | aurade | ash/display/*, wayland_{output,screen,window}, display_manager.cc | complement | no (same files as NEO, hunks differ) | multi-monitor; wayland hunks only affect the nested case | 0027 (area) |
| 0123-settings-scale-resolution-per-monitor | aurade | display.html/ts, device_display_handler.cc (weston) | out | no | weston.ini mechanism (Get/WriteWestonMode) | 0027 |
| 0124-sharp-subpixel-text | aurade | display_manager.cc (:557), fontconfig_util.* | complement | no (same file as NEO 0011, hunk differs) | subpixel + fontconfig | - |
| 0125-desks-rotation-software | aurade | screen_rotation_animator.cc, layer_util.* | complement | no | desks/rotation in software | 0090 |
| 0126-monitor-turned-in-settings | aurade | aura_display_source.*, window_tree_host_manager.cc | complement | no | rotation via compositor | 0027, 0122 |
| 0127-linux-media-players-media-controls | aurade | mpris_media_bridge.* (new) | complement | no | MPRIS → media controls | - |
| 0128-linux-tray-icons-status-area | aurade | status_notifier_host.* (new), interactive_tray_icon.* | out | yes (0005) | duplicate of NEO 0005 (SNI watcher) | - |
| 0129-apps-install-from-launcher | aurade | aurade_install_provider.* (new) | cros | no | today pacman via hostctl; → HostBridge.Packages (MVP stub) | helpers |
| 0130-lock-screen-locks-password | aurade | logind_lock_bridge.* (new), screen_locker.cc | complement | no | lock + password via logind | 0001–0003, 0004 |
| 0131-power-menu-offers-sleep | aurade | power_button.cc | complement | no | sleep in the power menu | 0024 (cros/ version) |
| 0132-volume-bubble-waits | aurade | pipewire_cras_audio_client.cc | complement | no | volume bubble on demand | 0023 |
| 0133-desktop-wakes-sleep-locked | aurade | power_prefs.cc, fake_power_manager_client.cc | complement | no | wakes locked and drawing | 0024 (cros/), 0130 |
| 0134-tooltips-stay-on-screen | aurade | tooltip_aura.cc | complement | no | tooltips stay on screen | - |
| 0135-sound-devices-short-names | aurade | pipewire_cras_audio_client.cc | complement | no | short audio device names | 0023 |
| 0136-debug-port-links-timezone | aurade | aurade_browser_service.* (new) | complement | no | closes debug, opens links, timezone (rename) | - |
| 0137-volume-mute-follow-sound-card | aurade | pipewire_audio_route.h (new), pipewire client | complement | no | volume/mute follow the sound card | 0023 |
| 0138-release-builds-log-dump-checks | aurade | base/check.cc | complement | no | DumpWillBeCheck log | - |
| 0139-the-desktop-is-named-aurade | aurade | *.grd/*.grdp (31 files) | cros | no | AuraDE → Cros branding (mandate) | - |
| 0140-translations-follow-the-name | aurade | *.xtb (729 files, 127k lines) | cros | no | translations follow the brand; regenerate for Cros | 0139 (cros/) |
| 0141-account-without-given-name-title | aurade | people_section.cc | complement | no | account title without a name | 0001 |
| 0142-browsers-builtin-ai-gemma | aurade | services/on_device_model/aurade/* | out | no | local AI (anti-goal) | - |
| 0143-android-apps-start-service | aurade | arc_aurade_bridge/bus/client_adapter.* | out | no | Android (out of scope) | - |
| 0144-android-settings-page-on-off | aurade | android_apps_subpage.*, arc_session_manager.cc | out | no | Android | 0143 |
| 0145-android-permissions-no-duplicates | aurade | crostini_apps.cc + arc bridge | out | partial (0007) | Android (+ dep 0021) | 0021, 0143 |
| 0146-android-windows-desktop-caption | aurade | xdg_shell.cc | out | no (same file as NEO 0001, Android hunk) | Android | - |
| 0147-android-stays-running-restart | aurade | arc_aurade_client_adapter.cc | out | no | Android | 0143 |
| 0148-android-app-info-own-screen | aurade | arc_aurade_bridge.cc | out | no | Android | 0143 |
| 0149-android-bridge-notification-switch | aurade | arc_aurade_bridge.cc | out | no | Android | 0143 |
| 0150-notification-server-inline-reply | aurade | desktop_notification_service.* (0037) | out | yes (0006, via 0037) | depends on dropped 0037; inline text is a gap | 0037 |
| 0151-android-phone-tablet-sizes | aurade | arc_app_list_prefs.*, compat_mode/* | out | no | Android | 0143 |
| 0152-android-apk-downloads-install | aurade | download_item_notification.cc | out | no | Android (APK) | 0143 |
| 0153-android-windows-take-files-drag | aurade | chrome_security_delegate.cc | out | no | Android (drag) | 0143 |
| 0154-files-rows-dragged-other-windows | aurade | aurade/ui/file_{list,row}.ts | complement | no | dragging rows to other windows | 0078, 0081 |
| 0155-files-dragged-out-android | aurade | chrome_security_delegate.cc | out | no | Android (drag) | 0143, 0153 |
| 0156-android-window-modes-phone-tablet | aurade | ash_strings.grd | out | no | Android (strings) | 0143 |
| 0157-android-windows-stay-on-screen-grow | aurade | arc_resize_lock_manager.cc | out | no | Android | 0143, 0151 |
| 0158-android-settings-shows-as-is-now | aurade | android_apps_subpage.ts | out | no | Android | 0144 |
| 0159-system-disks-not-new-drives | aurade | disk_mount_manager.cc (:1035, is_hidden) | complement | no | filters system disks (generic) | 0032 (same file) |
| 0160-glic-can-answer-gemma | aurade | glic_pwc_policy_delegate.cc, glic_enabling.cc | out | no | AI (anti-goal) | 0142 |
## Summary

Counts by class (177 total = 17 neolacros + 160 aurade):

- base: 15 (NEO 0001–0003, 0005–0009, 0011–0017)
- complement: 119 (all AuraDE, listed below in apply order)
- cros: 11 (NEO 0004, 0010; AUR 0015, 0024, 0033, 0035, 0051, 0096, 0129, 0139, 0140)
- out: 32 (AUR 0021, 0022, 0026, 0029, 0037, 0098, 0100, 0101, 0105, 0107,
  0109, 0118, 0120, 0123, 0128, 0142–0149, 0150, 0151, 0152, 0153, 0155,
  0156, 0157, 0158, 0160)

Complements in apply order (`aurade/` lane, after `neolacros/`):

- `0001 0002 0003 0004 0005 0006 0007 0008 0009 0010`
- `0011 0012 0013 0014 0016 0017 0018 0019 0020`
- `0023 0025 0027 0028 0030 0031 0032 0034 0036 0038`
- `0039 0040 0041 0042 0043 0044 0045 0046 0047 0048`
- `0049 0050 0052 0053 0054 0055 0056 0057 0058 0059`
- `0060 0061 0062 0063 0064 0065 0066 0067 0068 0069`
- `0070 0071 0072 0073 0074 0075 0076 0077 0078 0079`
- `0080 0081 0082 0083 0084 0085 0086 0087 0088 0089`
- `0090 0091 0092 0093 0094 0095 0097 0099 0102 0103`
- `0104 0106 0108 0110 0111 0112 0113 0114 0115 0116`
- `0117 0119 0121 0122 0124 0125 0126 0127 0130 0131`
- `0132 0133 0134 0135 0136 0137 0138 0141 0154 0159`
Top 5 rebase risks (158→160):

1. `0117` × NEO 0001: both add the `cursor-shape-v1` include on the same line.
   This is a sure conflict. Keep one, and apply only the wp_cursor_shape manager.
2. `0002` OOBE (21 files): TS screens + handlers + wizard. The login stack
   churns between majors. Drags along: 0003, 0036, 0093–0095, 0097.
3. `0027` + `0031` in device_display_handler.cc: the weston.ini hunks
   (Get/Write WestonMode) are interleaved with generic scaling. Drop weston
   without breaking `SetAuraDisplayScale`. Drags along: 0034 (fixtures), 0126.
4. `0032` disk_mount_manager.cc (16 hunks): Storage*/mounting via HostBridge;
   same file in 0034 and 0159. Needs a working bridge (Task 5) to validate.
5. `0122` multi-monitor (23 files): ash/display + ozone-wayland + hunks in the
   same display_manager.cc as NEO 0011 (different positions, but a hot area).
   Separate volume: `0140` (729 .xtb files, 127k lines) is mechanical regeneration.

Open questions for the author:

1. GUIDE.md does not exist in Labs/aurade. Which doc is the reference?
   (We use README + docs/ + SERIES.)
2. Confirm dropping the crostini+weston route (`0021` and its children). We lose
   DISPLAY/xwayland (`0098`), theme (`0100`, part of `0113`), badges (`0118`) and
   the package watcher (`0109`). Port them as `cros/` after the MVP?
3. `0089` (loopback CSP for auradefs): is there an equivalent Cros service? If
   not, drop `0089` at Step 2.
4. Confirm that `0026` (top shelf) stays outside the MVP. Does the default shelf stay at the bottom?
5. Confirm that Packages stays NotSupported in the MVP (`0033`, `0129`)?
6. `0024`: confirm logind over D-Bus (elogind or logind) as the `cros/` power
   mechanism (no systemctl)?
7. `0123` (per-monitor scaling UI via weston.ini): confirm the drop? It is a
   known gap in the MVP.
8. `0150` inline reply: NEO 0006 covers actions, but inline reply is a gap.
   Implement it in `cros/` after the MVP?

## TODO cros/: later work (rebase batch + Tasks 5–6)

Done in this batch: `cros/0004` + `cros/0010` (neutral versions of NEO 0004/0010).
Done in batch R1: `cros/0015` (neutral version of AUR 0015): a package install task
through a pluggable backend (`/usr/bin/cros-system-helper`, override with
`CROS_SYSTEM_HELPER`; extensions `.deb .rpm .pkg.tar.zst .pkg.tar.xz`; title
"Install package"; no helper = no-op). Prerequisite for `aurade/0032` (SERIES
position: right before 0032). Depends on the system-helper (Task 5) for the real install.
Done in batch R2: `cros/0051` (neutral version of AUR 0051): Files palette → Cros.
Same `--cros-sys-*` roles, values from the Cros theme table (`cros-themes`
gen_cros_themes.py: primary blue #0b57d0/#a8c7fa, secondary cyan, tertiary green).
Same structure and selector as the original. Prerequisite for `aurade/0054`
(SERIES position: right before 0054; the css hunks of 0054/0056/0057/0060/0073/0076 anchor on it).
Done in batch R3 (overlaps with neolacros, only what NEO does not have):
`aurade/0112` = `PrimaryProfile()` fallback (lookup → shelf profile) under the
`xdg:` matching of NEO 0007 (160: SessionManager + BrowserContextHelper). The
shelf item itself comes from NEO. `aurade/0117` = real wp_cursor_shape manager
(shape → `Pointer::SetCursorType`). The include/dep/global from NEO 0001 are
reused, and NEO's record-only stub is removed (two globals for the same
interface cannot coexist). Without 0117 the cursor never changed.
Done in batch R3: `cros/0024` (neutral version of AUR 0024): power via logind
D-Bus. New `LogindPowerClient` (PowerOff/Reboot/Suspend + PrepareForSleep), with
its own thread and bus, like the lock bridge. The fake client has sysfs
battery/backlight (env `CROS_USE_HOST_POWER_STATUS`) and `OnPrepareForSleep`.
Shutdown and restart go through logind. New "Restart Cros" item in the menu (new
string/view id). No lid handling (gap: logind runs HandleLidSwitch, and Ash does
not see the lid state). SERIES position: right before 0131 (textual prerequisite
of 0133, behavioral one of 0131). Answers TRIAGE Q6 (yes: logind, no systemctl).
Done in batch T4: `cros/0011` (new, no AuraDE original): build on NixOS without a
sysroot. `build/rust/gni_impl/libclang_args.gni` adds the result of `exec_script`
in `build/cros_nix_libclang_args.py` (new) to `_libclang_extra_args`. That script
returns the `-isystem` flags from `CROS_NIX_CFLAGS` (exported by build.sh), and
`[]` when unset (no-op outside nix). Without it, bindgen and Crubit fail because
system headers are missing. SERIES position: right after `cros/0010`.
Done in batch T4: `cros/0012` (new, no AuraDE original): v8 metagen on NixOS
without a sysroot. `v8/tools/metagen/metagen.py` adds the `-isystem` flags from
`CROS_NIX_CFLAGS` to the parse flags (no-op when unset). It also drops flags that
the system libclang (21) does not know (`-fdiagnostics-show-inlining-chain`,
`-fno-lifetime-dse`, `-fsanitize-ignore-for-ubsan-feature=*`). None of them matter
for AST harvesting. SERIES position: right after `cros/0011`.
Done in batch T4: `cros/0013` (new, no AuraDE original): the webrtc camera factory
builds on chromeos with `rtc_use_pipewire`, but `//components/dbus` only pulled in
`dbus/xdg` under `is_linux`. The link then failed with `CameraPortal` undefined.
On chromeos + pipewire, the patch pulls in only the new `xdg:camera_portal` target
(camera + request, without thread_linux, which is `#error` on chromeos; only the
background and file-transfer portals use thread_linux). SERIES position: right after `cros/0012`.
Done in batch T4: `cros/0014` (new, no AuraDE original): `WEBRTC_USE_PIPEWIRE`
includes `xdg_session_details.h` (it needs gio) through `input_injector_metadata.h`
on chromeos with `rtc_use_pipewire`. But the `:gio` config only existed in the
`is_linux` block of another target. The patch adds the config to the
`platform_interfaces` target under chromeos + pipewire. SERIES position: right after `cros/0013`.
Done in batch T4: `cros/0016` (new, no AuraDE original): `language_pack_font_service.cc`
includes `fontconfig_util.h` (it needs `fontconfig/fontconfig.h`). But the target
only listed `//ui/gfx`, which depends on fontconfig without exporting it. Upstream
gets around this through the sysroot. The patch adds `//third_party/fontconfig`
to the target's deps. SERIES position: right after `cros/0014`.
Done after T4: `cros/0017` (new, no AuraDE original): nested Ash
(`--ozone-platform=wayland`) segfaulted at startup. `DisplayConfigurator::Init`
dereferenced a null delegate (ozone wayland/x11/headless/cast return nullptr) with
`configure_displays` true (forced by `neolacros/0014`). The patch turns
configuration off in `Init` when there is no delegate (host-window behavior). It
excludes wayland/x11 from `configure_displays` in the `DisplayManager` ctor, and
guards the other derefs with `configurator_disabled()` (`Take/RelinquishControl`,
`GetSeamlessRefreshRates`, `SetColor*/SetPrivacyScreen`). DRM is unchanged (the
delegate is always non-null). SERIES position: right after `cros/0024` (nothing
later touches these files).
Done after T4: `cros/0019` (new, no AuraDE original): `use_libinput=true` builds
`libinput_event_converter.h`. Its 5 raw pointers (`event_`, `device_`, `li_`,
`dispatcher_`, `cursor_`) fail the chromium-rawptr plugin. The patch converts them
to `raw_ptr` (same style as `touch_event_converter_evdev.h`, no behavior change).
SERIES position: right after `cros/0018` (only it touches these files).
Still to write (AuraDE originals in parentheses):
- `cros/0033` (AUR 0033): `org.cros.HostBridge.Packages` → NotSupported (MVP stub).
- `cros/0035` (AUR 0035): palette/type for Cros (`font_family_cros_*`).
- `cros/0096` (AUR 0096): about page + Cros wallpapers (no pacman/Arch).
- `cros/0129` (AUR 0129): install apps via HostBridge.Packages (MVP stub).
- `cros/0139` (AUR 0139): AuraDE → Cros branding in the .grd/.grdp files.
- `cros/0140` (AUR 0140): regenerate the .xtb files for the Cros brand.
- Remove the `0032`/`0034` entries from `.brand-gate-ignore` once the pacman hunks
  (DROP) are gone after the rebase.
- Answer the 8 open questions above (they go to the rebase batch).


## Bluebird pilot round 2 (device: Chromebook Bluebird, Void glibc+runit)

Done: `cros/0020` (new, no original): PipeWire audio by default in local accounts.
`CrasAudioClient::Initialize` prefers `PipeWireCrasAudioClient` when
`--cros-enable-local-accounts` is present. The `!IsRunningOnChromeOS()` check in
`InitializeFake` never fires, because NEO 0014 forces the runtime to true. Without
this, Ash uses `CrasAudioClientImpl` against a CRAS that does not exist, and the
volume slider disappears. SERIES position: at the end (after `aurade/0023`, the
only earlier change to the file). Session-side pair: `cros-session` starts the
PipeWire stack (`cros-audio ensure`) before Ash.
Done: `cros/0021` (new, no original): Terminal without NO_NEW_PRIVS in local
accounts. `ProcessProxy::LaunchProcess` allows new privileges with
`--cros-enable-local-accounts`. (The `!IsRunningOnChromeOS()` check never fires:
the runtime is forced to true by NEO 0014.) Without this, `sudo` in Cros Terminal
fails with "no new privileges flag is set". SERIES position: at the end (after
`aurade/0012`, the only earlier change to the file).
Done: `cros/0022` (new, no original): Files uses the real folders.
`IsCrosLocalAccountMode` now depends only on `--cros-enable-local-accounts` (the
`!IsRunningOnChromeOS()` check never fires: NEO 0014 forces the runtime to true).
This turns on "My files", which is the existing $HOME. `GetOverriddenDownloadsFolder`
gets the local-account branch for XDG_DOWNLOAD_DIR. It mirrors
`GetDefaultDownloadDirectoryForLinuxChromeOS`, whose CHECK prevents calling it.
Screenshots go to XDG_PICTURES_DIR/Screenshots (`ChromeCaptureModeDelegate`,
created in advance by the session). SERIES position: at the end (after
`aurade/0001`/`0013`, earlier changes to path_util).
Fix-myfiles revision: with the runtime forced (NEO 0014), `base::GetHomeDir`
returns `/`. The mount was therefore `/`, which collided with the system mounts.
It now honors $HOME with the session switch. `MountDownloadsVolume` no longer
hits a CHECK. It falls back to the profile's MyFiles and logs LOG(ERROR).
Done: `cros/0023` (new, no original): mouse scroll in the evdev fallback.
`EventConverterEvdevImpl` (which serves mice with USE_EVDEV_GESTURES=false)
converts REL_WHEEL/REL_HWHEEL and the HI_RES variants into
`DispatchMouseWheelEvent` (53px per notch, 120 ticks per notch; horizontal is
negated, as in libinput/Wayland). Without this the pointer moves but the wheel
does not scroll. SERIES position: at the end (no earlier changes to these files).
Done: `cros/0025` (new, no original): the top-row Overview key toggles overview
again. It rebinds `VKEY_MEDIA_LAUNCH_APP1` + `EF_NONE` to `kToggleOverview`.
(`aurade/0006` removed that binding when Super was given to overview on the
desktop. On a Chromebook the physical key sends MEDIA_LAUNCH_APP1.) Back, refresh,
fullscreen, brightness and volume were already bound. Search arrives as
BROWSER_SEARCH through the rewriter. SERIES position: at the end (after
`aurade/0006`, the only earlier change).
Done: `cros/0026` (new; covers the backlog item "cros/0019 hide Play Store/ARC".
The number 0019 was already taken by libinput): no store or browser of its own.
Default pins become Files/Terminal/Settings. The `cros-default` migration unpins
Chrome/Play Store/Mall/Google Apps in existing profiles. It skips
EnsureChromePinned and the Gemini/NB/Mall pins. Mall is disabled (`IsAppEnabled`).
The launcher hides kChromeAppId, Play Store and Mall.
`CrosBrowserService::OpenURL` sends http(s) to `platform_util::OpenExternal`
(xdg-open on the host). file:// stays in the engine. Play Store settings were
already gated by IsArcAllowed. SERIES position: at the end (after `aurade/0136`,
the only earlier change). Session-side pair: `cros-open-url` routes http(s) through
xdg-open. cros-browser.desktop moves out of cros-session.
Fix-myfiles revision: without the Chrome pin, `InsertPinsAfterChromeAndBeforeFirstPinnedApp`
hit a CHECK on an invalid ordinal. It now anchors before the first pin (or the
initial ordinal when the shelf is empty). The CHECK is now gated to non-Cros builds.
Done: `cros/0027` (new, no original): display names for local accounts.
`EnsureUsersLoaded` fills `display_name` from the GECOS field (first field, login
as fallback) when no name is stored. The internal id USER@local.cros stays
unchanged. It covers login, lock, quick settings and Settings (all read
`User::GetDisplayName`). It is in-memory, so a new GECOS shows up at the next
login. SERIES position: at the end (after `aurade/0001`, the only earlier change).
## Bluebird pilot round 3 (device: Chromebook Bluebird, Void glibc+runit)

Done: `cros/0028` (new, no original): write operations in the Files shell. Port
verbs `createFile`/`createDirectory`/`rename` (exclusive: a taken name returns
`already-exists`, a new code). Mock and `ChromeOsBackend` implementations, plus a
fake, and `mutate` contract cases (eight, for both backends). The shell gets New
file/New folder buttons, a name dialog, clipboard (Ctrl+C/X/V), Delete to trash,
F2 rename, and Enter/double-click opening with the default task. Read-only volumes
disable creation. Copy/move/paste reuse the existing `startIo` (no new verb).
SERIES position: at the end (after `aurade/0088`, which owns the shell).
Done: `cros/0029` (new, no original): `local_root` volumes wired up.
`RegisterCrosLocalRootVolumes` was dead behind a `!IsRunningOnChromeOS()` gate (the
runtime is forced to true by NEO 0014). The `--cros-enable-local-accounts` switch
alone now selects local mode, so Computer/Home/Desktop/... mount. SERIES position:
at the end (after `aurade/0013` + `cros/0022`, earlier changes).
Done: `cros/0030` (new, no original): XDG apps in the launcher.
`PublisherHostImpl::Initialize` creates the `XdgDesktopAppPublisher` at
local-account login. Before, it was created lazily in the window tracker, so the
launcher was always empty. It filters out non-applications and hidden entries
(`Type`, `NoDisplay`/`Hidden`). `LoadIcon` resolves PNG files in hicolor/pixmaps
off the UI thread, with a fallback to the default icon. Launches use the env from
A1. An INFO log reports the published count. SERIES position: at the end (after
`neolacros/0007` + `cros/0010`, earlier changes).
Done: `cros/0031` (new, no original): environment for apps launched from Terminal.
In local accounts, `ProcessProxy::LaunchProcess` sets `WAYLAND_DISPLAY` to the exo
socket (switch, then `EXO_WAYLAND_DISPLAY`, then `exo-wayland-0`). It also sets
`DISPLAY` for the satellite, `XDG_SESSION_TYPE=wayland`, and the five toolkit
defaults, each only when unset. It is the twin of the publisher 0030 table.
Without this, apps opened on the wrong compositor (nested) or on no display at
all (device). SERIES position: at the end (after `aurade/0012` + `cros/0021`).
Done: `cros/0032` (new, no original): the exo socket no longer needs the `wayland`
group. The WARNING is gone in local accounts (now VLOG, since a single-user
session does not need the group). The EPERM tolerance on chown now applies with
the session switch. (The runtime check is dead: it is forced to true.) SERIES
position: at the end (after `neolacros/0001+0002`, `cros/0010`, `aurade/0018+0117`,
earlier changes in server.cc).
Done: `cros/0033` (new, no original): crash when pressing Super/Search before the
IME is initialized. `GetFocusedTextInputClient` (copies in
`quick_insert_caps_lock_bubble_controller.cc` and `quick_insert_controller.cc`)
dereferenced a null `IMEBridge::Get()`. It was a SEGV_MAPERR on the desktop, before
any text field had focus. Null checks at both sites. Found while checking item B
(keyboard launcher). SERIES position: at the end.
Done: `cros/0034` (new, no original): internal drop in the Files shell.
`aurade/0154` only exported drag to other windows. With no drop handler, dragging
onto a folder in the same window moved nothing. `FileList` gets
dragover/dragleave/drop/dragend on folder rows (`fs/tag` marker, highlight,
`dropEffect=move`) and the `onDropOnFolder` option. The shell moves files through
the existing `runIo('move', …)` (the same path as Ctrl+X/paste), with a read-only
volume guard. SERIES position: at the end.
Removed in L6b: `aurade/0076`–`0089` (the Files redesign: shell CSS, the whole
`cros/` tree 0077–0087, the `#cros-shell` mount over the stock UI in 0088, and the
service loopback CSP in 0089), `aurade/0154` (drag-out of the redesign rows),
`cros/0028` (write ops of the redesign backend), and `cros/0034` (internal drop of
the redesign). Files goes back to the stock Chromium 160 UI, with the
`aurade/0039`–`0075` improvements visible. Local volumes (`aurade/0013`,
`cros/0022`, `cros/0029`) are unchanged. The patch files left the repo (git
history keeps them). The full lines are still in `Labs/aurade/patches/`.
Done in L6b (item 1): `cros/0035` (new): the undo-rename toast strings
(`aurade/0069`) existed in the .grdp but were never exported through `SET_STRING`.
The first rename in the stock UI died in an assertion dialog: "Could not find
value for CROS_RENAME_UNDO_TOAST". `cros/0036` (new): "Open with" in the stock UI
through AppService. The XDG publisher publishes intent filters from the
`MimeType=` of the .desktop files and implements `LaunchAppWithIntent` (the
%f/%u/%i/%c/%k substitutions in Exec, with the environment from `cros/0031`).
`app_service_file_tasks` accepts `kRemote` with the `xdg:` prefix as a Crostini
task. With no Chromium default, `file_tasks` follows the distro's `mimeapps.list`
default. `cros/0038` (new): local volumes are marked non-watchable in local
accounts. The directory watcher never delivers events for these overlapping
mounts, so the list went stale after paste or delete. The DirectoryModel now
rescans when the IO tasks finish.
Done in L6b (item 2): `cros/0037` (new): window-to-XDG-app matching for the shelf.
The publisher resolves app_id/startup_id against the desktop id, `StartupWMClass`,
and the Exec basename (flatpak-aware). It tries an exact match first, then a
case-insensitive one, with a fallback to the last component of the reverse-DNS
app_id. It is used in both `OnWindowVisibilityChanged` and the tracker's
`GetShelfAppId`, so the instance and the item agree. The matching idea comes from
AuraDE Labs `0021`, adapted to the exo ids.
Done in L6b (item 3, shell side): `cros/0039` (new): `RegisterCrosLocalRootVolumes`
registered fixed English folders ($HOME/Desktop etc.). The local backend created
those directories at startup, which brought back what the session had cleaned up.
It now registers the XDG directories resolved from user-dirs.dirs (localized
names, absolute paths outside $HOME). It registers nothing when the key is missing
from the file.
Done in L6b (item 3, shell side): `cros/0040` (new): in
`GetOverriddenDownloadsFolder`, the XDG branch from `cros/0022` came after the
registered mount branch. `MountDownloadsVolume` registers MyFiles under the name
"Downloads", so the XDG branch never ran. Downloads was always $HOME/Downloads,
which DownloadPrefs recreated at startup. The order is reversed in local-account mode.
