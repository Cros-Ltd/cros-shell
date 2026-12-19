# Triagem híbrida neo-lacros + AuraDE (Task 3, Steps 0–1)

Base: neo-lacros 17 patches (Chromium 160.0.8177.0). Complementos: AuraDE
158.0.8115.0 rebaseados p/ 160. Overlap julgado por arquivos+hunks, não nomes.
Weston→fora. Arch/pacman/marca→cros. NEO 0004/0010→cros (mandato).

| patch | origem | arquivos-chave tocados | classe | coberto-por-neolacros | motivo | depende de |
|---|---|---|---|---|---|---|
| 0001-exo-wayland-protocols | neolacros | exo/wayland/{server,xdg_shell}.cc | base | — | xdg-activation/foreign/drag/icon, cursor-shape-v1, primary-selection | — |
| 0002-exo-text-input-v3-ime-v2 | neolacros | exo/wayland/{server,zwp_text_input_manager_v3}.cc | base | — | text-input-v3 + input-method-v2 no exo | — |
| 0003-ozone-drm-evdev-libseat | neolacros | drm_display_host_manager.*, input_device_opener_evdev.* | base | — | DRM-master sem privilégio + VT via libseat | — |
| 0004-ash-arch-standalone-gn | neolacros | ash/BUILD_ash_standalone.gn, shell_ash_fdo_desktop.cc (novos) | cros | — | verter p/ GN neutro (msm efeito: fdo_desktop, libseat, sem sysroot) | — |
| 0005-ash-sni-tray-host | neolacros | tray/{sni_tray_host,imaged_tray_icon}.*, shell.* | base | — | host SNI org.kde.StatusNotifierWatcher | — |
| 0006-ash-fd-notifications-host | neolacros | notification_center/freedesktop_notifications_host.* | base | — | servidor org.freedesktop.Notifications (c/ actions) | — |
| 0007-ash-xdg-app-publisher-shelf | neolacros | publishers/xdg_desktop_apps.*, app_window_crostini_tracker.cc | base | — | publisher xdg: .desktop → shelf/launcher | — |
| 0008-ash-shell-only-mode | neolacros | ash_switches.h, session_restore.cc, chrome_shelf_controller.cc | base | — | modo só-shell (sem browser) | — |
| 0009-ash-kimpanel-host | neolacros | system/ime/kimpanel_host.*, shell.* | base | — | host Kimpanel p/ IME | — |
| 0010-ash-m160-arch-compile-fixes | neolacros | 26 arqs (0001–0009: BUILDs, shell, hosts, exo, ozone) | cros | — | msm fixes m160 em versão neutra (typo, deps gfx/codec/menus) | base 0001–0009 |
| 0011-ash-drm-non-cros-display-egl | neolacros | display_{configurator,manager}.cc, drm_display_host_manager.cc | base | — | display non-CrOS + EGL em DRM | — |
| 0012-ash-kimpanel-dbus-drm-shell | neolacros | shell.cc, kimpanel_host.cc | base | — | kimpanel via D-Bus + shell DRM | 0009 |
| 0013-ash-ime-keyboard-drm-cursor | neolacros | input_method_configuration.cc, drm_{cursor,window_host}.cc | base | — | IME/teclado + cursor DRM | — |
| 0014-ash-always-chromeos-runtime | neolacros | base/system/sys_info_chromeos.cc | base | — | força runtime chromeos fora do CrOS | — |
| 0015-ash-runtime-checks-tolerant | neolacros | crashpad_linux.cc, mojo connection_helper.cc | base | — | tolera ausência de daemons CrOS | — |
| 0016-ash-cros-dbus-tolerant | neolacros | chromeos/.../cros_dbus_service.cc | base | — | tolera D-Bus sem serviços CrOS | — |
| 0017-ash-eol-null-context | neolacros | eol/eol_notification.cc | base | — | null-context em notificação EOL | — |
| 0001-local-accounts-core | aurade | user_manager_impl.cc, user.h, drive/file_system_util.cc | complemento | não | contas locais (flag→CROS_) | — |
| 0002-local-account-oobe | aurade | login/screens/{aura_local_account,user_creation}.*, wizard_controller.cc | complemento | não | telas OOBE conta local (renomear aura_→cros_) | 0001 |
| 0003-local-account-login-flow | aurade | chrome_login_performer.cc, existing_user_controller.cc, signin/* | complemento | não | login sem GAIA/OAuth | 0001, 0002 |
| 0004-session-lifecycle-generic-linux | aurade | user_session_manager.cc, session_manager_client.cc | complemento | não | sessão sem session_manager CrOS (c/ shim T5) | — |
| 0005-skip-device-checks | aurade | ash/shell.cc (:2100), devicetype.cc | complemento | não (msm arq NEO, hunks≠) | pula checks de device CrOS | — |
| 0006-desktop-accelerators | aurade | accelerators.h, accelerator_configuration_provider.cc | complemento | não | aceleradores p/ teclado desktop | — |
| 0007-gradient-wallpaper | aurade | wallpaper_controller_impl.cc, wallpaper_view.cc | complemento | não | wallpaper gradiente sem servidor Google | — |
| 0008-ambient-local-backend | aurade | ambient_backend_controller_impl.* | complemento | não | ambient c/ backend local | — |
| 0009-misc-null-guards | aurade | desks/app_list/overview/capture (18 arqs) | complemento | não (≠NEO 0015/0017) | null-guards standalone | — |
| 0010-geolocation-default | aurade | geolocation_privacy_switch_controller.cc | complemento | não | default geolocalização | — |
| 0011-login-shelf-active-user-init | aurade | chrome_shelf_controller.cc, main_extra_parts_ash.cc | complemento | não (msm arq NEO 0008, hunks≠) | shelf no login p/ usuário ativo | 0001–0003 |
| 0012-terminal-native-exec | aurade | aurade_terminal/* (novo), terminal_private_api.cc | complemento | não | terminal nativo (renomear dir) | — |
| 0013-files-local-linux-volumes | aurade | volume_manager.*, path_util.cc, volume_manager_types.ts | complemento | não | volumes Linux (udisks2) no Files | — |
| 0014-files-archive-extraction | aurade | extract_io_task.{cc,h} | complemento | não | extração de archives | 0013 |
| 0015-files-package-install-task | aurade | install_package_virtual_task.{cc,h} | cros | não | hoje só .pkg.tar.* Arch; extensões por backend plugável | helpers system-helper |
| 0016-ozone-wayland-drm-linux-host | aurade | drm_display_host_manager.cc (:371), wayland_screen.*, wl_compositor.* | complemento | não (msm arq NEO 0003, hunk≠) | guard stale-delegate DRM + host aninhado | — |
| 0017-google-web-integration | aurade | account_manager_ui_handler.cc, preinstalled_web_apps.cc | complemento | não | sign-in web (evita dead-end GAIA) | — |
| 0018-startup-cleanups-generic-linux | aurade | system_web_app_manager.cc, exo/server.cc (chown socket) | complemento | não (msm arq NEO 0001/0002, hunks≠) | limpezas startup sem CrOS | — |
| 0019-metrics-local-state | aurade | per_user_state_manager_chromeos.cc, structured/* | complemento | não | métricas em estado local | — |
| 0020-tts-speech-dispatcher | aurade | tts_linux.cc, tts_platform_impl.cc | complemento | não | TTS via speech-dispatcher | — |
| 0021-linux-apps-integration | aurade | crostini_apps.* (AuraDeHost+weston+pacman-db) | fora | parcial (0007) | duplicata 0007 por outra via + weston aninhado + pacman-db | — |
| 0022-local-ai-manta-providers | aurade | manta/aurade_local_*_provider.* | fora | não | IA local (anti-objetivo) | — |
| 0023-audio-pipewire-settings | aurade | pipewire_cras_audio_client.*, cros_audio_config.*, audio.ts | complemento | não | áudio PipeWire + settings (lado Chromium) | helpers pipewire-cras |
| 0024-power-linux-host | aurade | shutdown_controller_impl.cc, power_button.cc | cros | não | hoje chama /usr/bin/systemctl; verter p/ logind D-Bus | helpers |
| 0025-diagnostics-linux-hardware | aurade | diagnostics_ui/backend/*, resources/* | complemento | não | diagnósticos em HW Linux | — |
| 0026-top-shelf-shell | aurade | shelf/* (35 arqs, 106 hunks) | fora | não | shelf-no-topo opcional fora do MVP | — |
| 0027-display-scaling-settings | aurade | display_configuration_controller.cc, device_display_handler.cc | complemento | não (msm arq NEO 0011, hunks≠) | escala/display; SOLTAR hunks weston.ini no rebase | — |
| 0028-runtime-resources-linux | aurade | l10n_util.cc, resource_bundle.cc | complemento | não | paths l10n/recursos em Linux | — |
| 0029-local-ai-history-embeddings | aurade | aurade_local_passage_embedder.* | fora | não | IA local (anti-objetivo) | — |
| 0030-accessibility-linux-tts | aurade | accessibility_controller.cc | complemento | não | a11y c/ TTS Linux | 0020 |
| 0031-input-display-wayland-lifecycle | aurade | keyboard_capability.cc, event_rewriter_delegate_impl.cc, wayland_* | complemento | não | teclado/evdev + fixes nested; SOLTAR hunks weston.ini | 0027 (só descartados) |
| 0032-desktop-host-bridge-integration | aurade | disk_mount_manager.cc (16), open_linux_task.*, private_api_mount.cc | complemento | não | HostBridge Storage*/montagem (org.cros.*); SOLTAR hunks crostini | helpers host-bridge |
| 0033-pacman-update-ui | aurade | update_engine_client.*, upgrade_detector_chromeos.cc | cros | não | → org.cros.HostBridge.Packages NotSupported (stub MVP) | helpers |
| 0034-runtime-and-ui-followups | aurade | disks, bluetooth, editor_menu, update_engine, history_embeddings | complemento | não | guards genéricos; SOLTAR history_embeddings + unittest pacman | 0023, 0027, 0031, 0032 |
| 0035-desktop-brand-palette | aurade | cros_ref_colors.json5, cros_gm3_typography.json5 | cros | não | paleta/tipo (font_family_aurade_*) → Cros | — |
| 0036-local-account-action-guard | aurade | aura_local_account_screen.cc, user_creation_screen.cc | complemento | não | guard ações conta local | 0002 |
| 0037-desktop-notifications | aurade | desktop_notification_service.* (novo) | fora | sim (0006) | duplicata NEO 0006 (org.fd.Notifications c/ actions) | — |
| 0038-shill-network-real-bus-linux | aurade | shill_clients.*, ash_dbus_helper.cc | complemento | não | shill no barramento real | helpers shill-nm-adapter |
| 0039-files-empty-states-and-search | aurade | empty_folder_controller.ts | complemento | não | Files: vazios/busca | — |
| 0040-files-human-modification-times | aurade | file_metadata_formatter.ts | complemento | não | datas legíveis | — |
| 0041-files-exact-byte-count | aurade | ui/file_table.ts | complemento | não | bytes exatos | — |
| 0042-files-selection-size | aurade | file_selection.ts, toolbar_controller.ts | complemento | não | tamanho seleção | — |
| 0043-files-exact-timestamp | aurade | ui/file_table.ts | complemento | não | timestamp exato | 0041 (msm arq) |
| 0044-files-copy-name | aurade | command_handler.ts, file_manager_commands.ts | complemento | não | copiar nome | — |
| 0045-files-folder-item-count | aurade | toolbar_controller.ts | complemento | não | contagem itens | 0042 (msm arq) |
| 0046-files-space-in-full | aurade | gear_menu.ts | complemento | não | espaço em menu | — |
| 0047-files-forty-two | aurade | toolbar_controller.ts | complemento | não | detalhe toolbar | 0042, 0045 |
| 0048-files-rename-expectations | aurade | naming_controller.ts | complemento | não | rename | — |
| 0049-files-copy-path | aurade | command_handler.ts, file_manager_commands.ts | complemento | não | copiar path | 0044 (msm arq) |
| 0050-files-paste-count | aurade | file_manager_commands.ts, file_transfer_controller.ts | complemento | não | contagem paste | 0044, 0049 |
| 0051-files-aurade-palette | aurade | file_manager.css | cros | não | paleta AuraDE → Cros (mandato) | — |
| 0052-files-no-blocking-stat | aurade | open_linux_virtual_task.{cc,h} | complemento | não | stat fora da UI thread | 0032 |
| 0053-files-type-icon-colour | aurade | file_types.css | complemento | não | cores ícones por tipo | — |
| 0054-files-status-bar | aurade | toolbar_controller.ts, file_manager.css | complemento | não | barra de status | 0042, 0045, 0047 |
| 0055-dbus-clients-fake-fallback | aurade | hermes_clients.cc, initialize_dbus_client.h | complemento | não (≠NEO 0015/0016) | fallback p/ fakes sem daemons | — |
| 0056-files-status-bar-free-space | aurade | toolbar_controller.ts | complemento | não | espaço livre na barra | 0054 |
| 0057-files-free-space-detail-warning | aurade | toolbar_controller.ts | complemento | não | detalhe/aviso espaço | 0056 |
| 0058-bluetooth-justworks-host-bridge | aurade | aurade_bluetooth_service.* (novo) | complemento | não | BT JustWorks via bridge (renomear) | helpers |
| 0059-files-remember-your-place | aurade | app_state_controller.ts | complemento | não | lembra posição | — |
| 0060-files-computer-shows-disks | aurade | aurade_devices_controller.ts (novo) | complemento | não | discos em Computador (renomear) | 0013 |
| 0061-files-how-big-is-that-folder | aurade | aurade_folder_size.ts (novo) | complemento | não | tamanho pasta (renomear) | — |
| 0062-files-what-this-folder-weighs | aurade | file_manager.ts, toolbar_controller.ts | complemento | não | peso pasta na toolbar | 0061, 0057 |
| 0063-files-folder-keeps-its-order | aurade | app_state_controller.ts | complemento | não | ordem persistente | 0059 (msm arq) |
| 0064-files-menus-stop-promising-chromeos | aurade | command_handler.ts, file_manager_commands.ts | complemento | não | menus sem promessas CrOS | 0044, 0049, 0050 |
| 0065-files-say-something-true | aurade | file_manager_strings.grdp | complemento | não | strings verdadeiras | — |
| 0066-files-duplicate | aurade | command_handler.ts | complemento | não | duplicar arquivo | 0064 |
| 0067-files-menu-reads-in-order | aurade | main.html | complemento | não | ordem do menu | — |
| 0068-files-sort-folders-by-weight | aurade | file_list_model.ts | complemento | não | ordenar por tamanho | — |
| 0069-files-undo-a-rename | aurade | file_manager.ts, naming_controller.ts | complemento | não | desfazer rename | 0048 |
| 0070-files-type-to-jump | aurade | list_container.ts | complemento | não | type-ahead | — |
| 0071-files-cut-file-stays-dimmed | aurade | aurade_cut_marks.ts (novo) | complemento | não | cut esmaecido (renomear) | — |
| 0072-files-escape-takes-back-cut | aurade | file_transfer_controller.ts | complemento | não | ESC desfaz cut | 0050, 0071 |
| 0073-files-bar-says-waiting | aurade | aurade_cut_marks.ts, toolbar_controller.ts | complemento | não | barra mostra pendente | 0071, 0057 |
| 0074-files-up-one-folder | aurade | main_window_component.ts | complemento | não | up restaura posição | — |
| 0075-files-refused-cut-says-so | aurade | aurade_cut_marks.ts, file_transfer_controller.ts | complemento | não | cut recusado avisa | 0071, 0072 |
| 0076-files-a-shell-of-its-own | aurade | widgets/xf_tree_item.ts | complemento | não | tree própria | — |
| 0077-files-seam-and-local-loop | aurade | file_manager/aurade/{port,session,ui,tests}/* (15 novos) | complemento | não | redesign: port+mock+harness (renomear; pkg.tar só fixture) | — |
| 0078-files-list-100k-rows | aurade | aurade/ui/file_list.ts (novo) | complemento | não | lista virtualizada | 0077 |
| 0079-files-empty-states-voice-tested | aurade | aurade/ui/copy.ts, file_list.ts | complemento | não | empty-states + voz testada | 0077, 0078 |
| 0080-files-sidebar-of-our-own | aurade | aurade/ui/sidebar.ts | complemento | não | sidebar própria | 0077 |
| 0081-files-window-talks-to-port | aurade | aurade/ui/{shell,places}.ts | complemento | não | shell+places sobre o port | 0077–0080 |
| 0082-files-back-forward-sideways | aurade | aurade/ui/{history,path_bar,toolbar}.ts | complemento | não | histórico/path/toolbar | 0081 |
| 0083-files-status-bar-quiet | aurade | aurade/ui/status_bar.ts | complemento | não | status bar do redesign | 0081, 0082 |
| 0084-files-real-backend-contract | aurade | aurade/adapter/chromeos_backend.ts | complemento | não | backend real + contrato | 0077 |
| 0085-files-adapter-finishes-port | aurade | chromeos_backend.ts, platform.ts | complemento | não | adapter completa port | 0084 |
| 0086-files-adapter-meets-machine | aurade | chromeos_backend.ts + probe | complemento | não | adapter na máquina | 0085 |
| 0087-files-contract-runs-on-machine | aurade | chromeos_platform.ts | complemento | não | contrato no HW | 0086 |
| 0088-files-redesign-becomes-window | aurade | aurade/app/mount.ts + 33 arqs | complemento | não | redesign vira a janela | 0077–0087 |
| 0089-files-window-may-reach-service | aurade | file_manager_ui.cc (CSP loopback) | complemento | não | CSP loopback; T5 decide (auradefs?) | 0088 |
| 0090-desktop-draws-without-gpu | aurade | exo_parts.cc, viz_process_transport_factory.cc | complemento | não | desenha sem GPU | — |
| 0091-gpu-failing-ends-in-software | aurade | gpu_data_manager_impl_private.cc | complemento | não | fallback software | 0090 |
| 0092-exo-refuses-windows | aurade | components/exo/display.cc | complemento | não | recusa janelas sem buffer | — |
| 0093-local-setup-without-google-prompts | aurade | user_creation.* (0002), core_oobe_handler.cc | complemento | não | OOBE sem prompts Google | 0002 |
| 0094-local-setup-skips-first-run | aurade | ai/gemini_intro, password_selection screens | complemento | não | pula telas first-run Google/IA | 0002 |
| 0095-local-setup-no-waits-or-guest | aurade | locale/perks/categories screens | complemento | não | OOBE sem esperas/guest | 0002 |
| 0096-about-and-wallpapers-on-arch | aurade | about_section.cc, os_about_page.ts, devicetype_utils.cc | cros | não | "pacman/Arch" → Cros + wallpapers Cros (mandato) | — |
| 0097-local-setup-shows-this-machine | aurade | aura_local_account.* (0002), display_size handlers | complemento | não | OOBE mostra a máquina | 0002 |
| 0098-linux-apps-language-gpu-x11-toast | aurade | crostini_apps.cc (LaunchAuraDeHostApp) | fora | parcial (0007) | depende 0021; DISPLAY/idioma viram gap p/ port cros/ | 0021 |
| 0099-launcher-skips-hidden-folders | aurade | app_list_controller_impl.cc, file_search_provider.cc | complemento | não | launcher pula ocultos + nomeia PC | — |
| 0100-linux-apps-follow-light-or-dark | aurade | crostini_apps.* (ApplyAuraDeHostColorScheme) | fora | parcial (0007) | depende 0021 (RefreshAuraDeHostApps) | 0021 |
| 0101-linux-apps-show-xpm-icons | aurade | crostini_apps.cc (InstallAuraDeHostIcon) + BUILD.gn | fora | parcial (0007) | depende 0021 (BUILD.gn≠NEO 0007) | 0021 |
| 0102-exo-outputs-have-names | aurade | wayland_display_observer.*, wl_output.h | complemento | não | outputs nomeados (X11 fica up) | — |
| 0103-exo-frames-look-like-ash | aurade | shell_surface_base.cc | complemento | não | frames exo = janelas Ash | — |
| 0104-ash-answers-appearance-portal | aurade | desktop_appearance_service.* (novo) | complemento | não | responde portal appearance | helpers portal |
| 0105-app-info-reads-like-linux-app | aurade | crostini_apps.* (pacman SIZE) + app-management UI | fora | parcial (0007) | depende 0021 + lê pacman; UI atrelada | 0021 |
| 0106-shared-memory-bgrx | aurade | shared_memory_image_backing.cc | complemento | não | fix formato BGRX | — |
| 0107-linux-apps-uninstall-from-app-info | aurade | app_uninstall_dialog_view.cc, app_item.ts | fora | parcial (0007) | confirmação uninstall pacman | 0021, 0032 |
| 0108-ash-asks-password-polkit | aurade | polkit_agent_service.* (novo) | complemento | não | agente polkit (pede senha) | — |
| 0109-linux-apps-packages-change | aurade | crostini_apps.* (RunAuraDePacmanUninstall) | fora | parcial (0007) | watcher pacman | 0021, 0032 |
| 0110-linux-apps-open-usable-size | aurade | shell_surface_base.cc | complemento | não | tamanho inicial usável | 0103 (msm arq) |
| 0111-linux-app-windows-take-focus | aurade | shell_surface_base.cc | complemento | não | foco ao abrir | 0103, 0110 |
| 0112-linux-app-windows-shelf-item | aurade | app_window_crostini_tracker.cc (PrimaryProfile) | complemento | não (msm arq NEO 0007, hunks≠) | shelf item via PrimaryProfile | — |
| 0113-kde-gtk-apps-desktop-colours | aurade | desktop_theme_exporter.* (novo) + crostini env | complemento | não | exporta tema p/ GTK; SOLTAR hunks crostini | 0104; 0021 (descartados) |
| 0114-aurade-files-folders-linux-apps | aurade | aurade_file_manager_service.* (novo) | complemento | não | serviço Files p/ pastas (renomear) | 0104 |
| 0115-linux-apps-choose-files | aurade | aurade_file_chooser_portal.* (novo) | complemento | não | portal chooser → Files (renomear) | 0114 |
| 0116-preinstalled-web-apps-empty-icons | aurade | preinstalled_web_app_manager.cc | complemento | não | ícones p/ web apps pré-inst. | 0017 (área) |
| 0117-linux-apps-desktop-cursors | aurade | wp_cursor_shape.* (novo), exo/server.cc | complemento | parcial (0001) | manager novo; include cursor-shape-v1 DUPLICA NEO 0001 | — |
| 0118-linux-apps-badge-launcher-icons | aurade | crostini_apps.* (AuraDeLauncherEntryFilter) | fora | parcial (0007) | badges atrelados ao publisher 0021 | 0021 |
| 0119-display-size-survives-scale | aurade | display_manager_util.cc | complemento | não | tamanho sobrevive a escala | — |
| 0120-weston-input-config-stops-growing | aurade | fake_input_device_settings.cc (WestonInputConfig) | fora | não | weston.ini input (sem Weston no Cros) | 0031 |
| 0121-google-web-apps-logos-no-manifest | aurade | external_app_resolution_command.*, preinstalled_web_apps.cc | complemento | não | logos sem manifest | 0017, 0116 |
| 0122-every-monitor-own-display-scale | aurade | ash/display/*, wayland_{output,screen,window}, display_manager.cc | complemento | não (msm arqs NEO, hunks≠) | multi-monitor; hunks wayland só afetam aninhado | 0027 (área) |
| 0123-settings-scale-resolution-per-monitor | aurade | display.html/ts, device_display_handler.cc (weston) | fora | não | mecanismo weston.ini (Get/WriteWestonMode) | 0027 |
| 0124-sharp-subpixel-text | aurade | display_manager.cc (:557), fontconfig_util.* | complemento | não (msm arq NEO 0011, hunk≠) | subpixel + fontconfig | — |
| 0125-desks-rotation-software | aurade | screen_rotation_animator.cc, layer_util.* | complemento | não | desks/rotação em software | 0090 |
| 0126-monitor-turned-in-settings | aurade | aura_display_source.*, window_tree_host_manager.cc | complemento | não | rotação via compositor | 0027, 0122 |
| 0127-linux-media-players-media-controls | aurade | mpris_media_bridge.* (novo) | complemento | não | MPRIS → media controls | — |
| 0128-linux-tray-icons-status-area | aurade | status_notifier_host.* (novo), interactive_tray_icon.* | fora | sim (0005) | duplicata NEO 0005 (watcher SNI) | — |
| 0129-apps-install-from-launcher | aurade | aurade_install_provider.* (novo) | cros | não | hoje pacman via hostctl; → HostBridge.Packages (stub MVP) | helpers |
| 0130-lock-screen-locks-password | aurade | logind_lock_bridge.* (novo), screen_locker.cc | complemento | não | lock + senha via logind | 0001–0003, 0004 |
| 0131-power-menu-offers-sleep | aurade | power_button.cc | complemento | não | sleep no menu energia | 0024 (versão cros/) |
| 0132-volume-bubble-waits | aurade | pipewire_cras_audio_client.cc | complemento | não | bolha volume sob demanda | 0023 |
| 0133-desktop-wakes-sleep-locked | aurade | power_prefs.cc, fake_power_manager_client.cc | complemento | não | acorda bloqueado e desenhando | 0024 (cros/), 0130 |
| 0134-tooltips-stay-on-screen | aurade | tooltip_aura.cc | complemento | não | tooltips na tela | — |
| 0135-sound-devices-short-names | aurade | pipewire_cras_audio_client.cc | complemento | não | nomes curtos áudio | 0023 |
| 0136-debug-port-links-timezone | aurade | aurade_browser_service.* (novo) | complemento | não | fecha debug, abre links, fuso (renomear) | — |
| 0137-volume-mute-follow-sound-card | aurade | pipewire_audio_route.h (novo), pipewire client | complemento | não | volume/mute seguem placa | 0023 |
| 0138-release-builds-log-dump-checks | aurade | base/check.cc | complemento | não | log de DumpWillBeCheck | — |
| 0139-the-desktop-is-named-aurade | aurade | *.grd/*.grdp (31 arqs) | cros | não | marca AuraDE → Cros (mandato) | — |
| 0140-translations-follow-the-name | aurade | *.xtb (729 arqs, 127k linhas) | cros | não | traduções seguem marca; regenerar p/ Cros | 0139 (cros/) |
| 0141-account-without-given-name-title | aurade | people_section.cc | complemento | não | título conta sem nome | 0001 |
| 0142-browsers-builtin-ai-gemma | aurade | services/on_device_model/aurade/* | fora | não | IA local (anti-objetivo) | — |
| 0143-android-apps-start-service | aurade | arc_aurade_bridge/bus/client_adapter.* | fora | não | Android (fora de escopo) | — |
| 0144-android-settings-page-on-off | aurade | android_apps_subpage.*, arc_session_manager.cc | fora | não | Android | 0143 |
| 0145-android-permissions-no-duplicates | aurade | crostini_apps.cc + arc bridge | fora | parcial (0007) | Android (+dep 0021) | 0021, 0143 |
| 0146-android-windows-desktop-caption | aurade | xdg_shell.cc | fora | não (msm arq NEO 0001, hunk android) | Android | — |
| 0147-android-stays-running-restart | aurade | arc_aurade_client_adapter.cc | fora | não | Android | 0143 |
| 0148-android-app-info-own-screen | aurade | arc_aurade_bridge.cc | fora | não | Android | 0143 |
| 0149-android-bridge-notification-switch | aurade | arc_aurade_bridge.cc | fora | não | Android | 0143 |
| 0150-notification-server-inline-reply | aurade | desktop_notification_service.* (0037) | fora | sim (0006, via 0037) | depende 0037 descartado; inline-text é gap | 0037 |
| 0151-android-phone-tablet-sizes | aurade | arc_app_list_prefs.*, compat_mode/* | fora | não | Android | 0143 |
| 0152-android-apk-downloads-install | aurade | download_item_notification.cc | fora | não | Android (APK) | 0143 |
| 0153-android-windows-take-files-drag | aurade | chrome_security_delegate.cc | fora | não | Android (drag) | 0143 |
| 0154-files-rows-dragged-other-windows | aurade | aurade/ui/file_{list,row}.ts | complemento | não | drag de linhas p/ outras janelas | 0078, 0081 |
| 0155-files-dragged-out-android | aurade | chrome_security_delegate.cc | fora | não | Android (drag) | 0143, 0153 |
| 0156-android-window-modes-phone-tablet | aurade | ash_strings.grd | fora | não | Android (strings) | 0143 |
| 0157-android-windows-stay-on-screen-grow | aurade | arc_resize_lock_manager.cc | fora | não | Android | 0143, 0151 |
| 0158-android-settings-shows-as-is-now | aurade | android_apps_subpage.ts | fora | não | Android | 0144 |
| 0159-system-disks-not-new-drives | aurade | disk_mount_manager.cc (:1035, is_hidden) | complemento | não | filtra discos sistema (genérico) | 0032 (msm arq) |
| 0160-glic-can-answer-gemma | aurade | glic_pwc_policy_delegate.cc, glic_enabling.cc | fora | não | IA (anti-objetivo) | 0142 |
## Resumo

Contagens por classe (177 no total = 17 neolacros + 160 aurade):

- base: 15 (NEO 0001–0003, 0005–0009, 0011–0017)
- complemento: 119 (todos AuraDE, lista abaixo em ordem de aplicação)
- cros: 11 (NEO 0004, 0010; AUR 0015, 0024, 0033, 0035, 0051, 0096, 0129, 0139, 0140)
- fora: 32 (AUR 0021, 0022, 0026, 0029, 0037, 0098, 0100, 0101, 0105, 0107,
  0109, 0118, 0120, 0123, 0128, 0142–0149, 0150, 0151, 0152, 0153, 0155,
  0156, 0157, 0158, 0160)

Complementos em ordem de aplicação (faixa `aurade/`, após `neolacros/`):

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
Top 5 riscos de rebase (158→160):

1. `0117` × NEO 0001: o include `cursor-shape-v1` é adicionado na msm linha
   por ambos — conflito certo; manter 1 e aplicar só o manager wp_cursor_shape.
2. `0002` OOBE (21 arqs): telas TS + handlers + wizard; login stack tem churn
   entre majors. Arrasto: 0003, 0036, 0093–0095, 0097.
3. `0027` + `0031` no device_display_handler.cc: hunks weston.ini (Get/Write
   WestonMode) entrelaçados com escala genérica; soltar weston sem quebrar
   `SetAuraDisplayScale`. Arrasto: 0034 (fixtures), 0126.
4. `0032` disk_mount_manager.cc (16 hunks): Storage*/montagem via HostBridge;
   msm arquivo em 0034 e 0159. Exige bridge funcional (Task 5) p/ validar.
5. `0122` multi-monitor (23 arqs): ash/display + ozone-wayland + hunks no msm
   display_manager.cc do NEO 0011 (posições distintas, mas área quente).
   Volume à parte: `0140` (729 .xtb, 127k linhas) é regeneração mecânica.

Perguntas abertas ao autor:

1. GUIDE.md não existe em Labs/aurade — qual doc é a referência? (Usamos
   README + docs/ + SERIES.)
2. Confirmar descarte da via crostini+weston (`0021` e filhos): perdem-se
   DISPLAY/xwayland (`0098`), tema (`0100`, parte `0113`), badges (`0118`) e
   watcher de pacotes (`0109`). Portar como `cros/` pós-MVP?
3. `0089` (CSP loopback p/ auradefs): existe serviço Cros equivalente? Se não,
   soltar `0089` no Step 2.
4. Confirmar `0026` (shelf no topo) fora do MVP — shelf padrão embaixo?
5. Confirmar Packages sempre NotSupported no MVP (`0033`, `0129`)?
6. `0024`: confirmar logind via D-Bus (elogind-ou-logind) como mecanismo
   `cros/` p/ power (sem systemctl)?
7. `0123` (UI de escala por monitor, via weston.ini): confirmar descarte?
   É gap conhecido no MVP.
8. `0150` inline-reply: NEO 0006 cobre actions, mas resposta inline é gap.
   Implementar em `cros/` pós-MVP?

## TODO cros/ — trabalho posterior (lote rebase + Tasks 5–6)

Feito neste lote: `cros/0004` + `cros/0010` (neutros de NEO 0004/0010).
Feito no lote R1: `cros/0015` (neutro de AUR 0015): task de instalação de
pacotes via backend plugável (`/usr/bin/cros-system-helper`, override por
`CROS_SYSTEM_HELPER`; extensões `.deb .rpm .pkg.tar.zst .pkg.tar.xz`;
título "Install package"; sem helper = no-op). Pré-requisito de
`aurade/0032` (posição em SERIES: logo antes de 0032). Depende do
system-helper (Task 5) para a instalação real.
Feito no lote R2: `cros/0051` (neutro de AUR 0051): paleta do Files →
Cros — mesmos roles `--cros-sys-*`, valores da tabela do tema Cros
(`cros-themes` gen_cros_themes.py: primary azul #0b57d0/#a8c7fa,
secondary ciano, tertiary verde); mesma estrutura/seletor do original.
Pré-requisito de `aurade/0054` (posição em SERIES: logo antes de 0054;
hunks css de 0054/0056/0057/0060/0073/0076 ancoram nele).
Feito no lote R3 (overlaps c/ neolacros, só o que NEO não tem):
`aurade/0112` = fallback `PrimaryProfile()` (lookup→shelf profile)
sob o matching `xdg:` do NEO 0007 (160: SessionManager +
BrowserContextHelper); o item de shelf em si é do NEO.
`aurade/0117` = manager wp_cursor_shape REAL (shape→`Pointer::
SetCursorType`); include/dep/global do NEO 0001 reaproveitados e o
stub record-only do NEO removido (2 globais p/ a msm interface não
coexistem; sem o 0117 o cursor nunca mudava).
Feito no lote R3: `cros/0024` (neutro de AUR 0024): power via
logind D-Bus — `LogindPowerClient` novo (PowerOff/Reboot/Suspend +
PrepareForSleep; thread+bus próprios como o lock bridge); fake client
c/ sysfs bateria/backlight (env `CROS_USE_HOST_POWER_STATUS`) e
`OnPrepareForSleep`; shutdown/restart via logind; item "Restart Cros"
no menu (string/view-id novos). Sem lid (gap: logind faz
HandleLidSwitch; Ash não vê o estado da tampa). Posição em SERIES:
logo antes de 0131 (pré-requisito textual de 0133, comportamental
de 0131). Responde TRIAGE Q6 (sim: logind, sem systemctl).
Feito no lote T4: `cros/0011` (novo, sem original AuraDE): build no NixOS
sem sysroot — `build/rust/gni_impl/libclang_args.gni` soma aos
`_libclang_extra_args` o resultado de `exec_script` em
`build/cros_nix_libclang_args.py` (novo), que devolve os `-isystem` de
`CROS_NIX_CFLAGS` (exportado pelo build.sh); `[]` quando unset (no-op
fora do nix). Sem ele, bindgen e Crubit falham por falta dos headers
do sistema. Posição em SERIES: logo após `cros/0010`.
Feito no lote T4: `cros/0012` (novo, sem original AuraDE): v8 metagen
no NixOS sem sysroot — `v8/tools/metagen/metagen.py` soma às flags
de parse os `-isystem` de `CROS_NIX_CFLAGS` (no-op quando unset) e
descarta flags que o libclang do sistema (21) não conhece
(`-fdiagnostics-show-inlining-chain`, `-fno-lifetime-dse`,
`-fsanitize-ignore-for-ubsan-feature=*`; todas irrelevantes p/
AST harvesting). Posição em SERIES: logo após `cros/0011`.
Feito no lote T4: `cros/0013` (novo, sem original AuraDE): o
factory webrtc de câmera compila no chromeos com
`rtc_use_pipewire` mas `//components/dbus` só puxava
`dbus/xdg` em `is_linux` → `CameraPortal` indefinido no link.
O patch puxa em chromeos+pipewire só o novo alvo
`xdg:camera_portal` (camera+request, sem thread_linux, que é
`#error` no chromeos e só os portais background/file-transfer
usam). Posição em SERIES: logo após `cros/0012`.
Feito no lote T4: `cros/0014` (novo, sem original AuraDE):
`WEBRTC_USE_PIPEWIRE` inclui `xdg_session_details.h` (precisa
de gio) via `input_injector_metadata.h` no chromeos com
`rtc_use_pipewire`, mas o config `:gio` só existia no bloco
`is_linux` de outro alvo; o patch adiciona o config ao alvo
`platform_interfaces` sob chromeos+pipewire. Posição em
SERIES: logo após `cros/0013`.
Feito no lote T4: `cros/0016` (novo, sem original AuraDE):
`language_pack_font_service.cc` inclui `fontconfig_util.h`
(precisa de `fontconfig/fontconfig.h`), mas o alvo só listava
`//ui/gfx`, que depende de fontconfig sem exportar; o upstream
escapa via sysroot. O patch adiciona `//third_party/fontconfig`
aos deps do alvo. Posição em SERIES: logo após `cros/0014`.
Feito pós-T4: `cros/0017` (novo, sem original AuraDE): Ash
aninhado (`--ozone-platform=wayland`) segfaultava no startup —
`DisplayConfigurator::Init` dereferenciava o delegate nulo
(ozone wayland/x11/headless/cast retornam nullptr) com
`configure_displays` true (forçado por `neolacros/0014`). O
patch desliga a configuração no `Init` sem delegate (comportamento
de host-window), exclui wayland/x11 do `configure_displays` no
ctor do `DisplayManager`, e guarda os demais derefs sem
`configurator_disabled()` (`Take/RelinquishControl`,
`GetSeamlessRefreshRates`, `SetColor*/SetPrivacyScreen`); DRM
inalterado (delegate sempre non-null). Posição em SERIES: logo
após `cros/0024` (nada depois toca nesses arquivos).
Feito pós-T4: `cros/0019` (novo, sem original AuraDE):
`use_libinput=true` compila `libinput_event_converter.h`, cujos
5 ponteiros crus (`event_`, `device_`, `li_`, `dispatcher_`,
`cursor_`) o plugin chromium-rawptr reprova; o patch verte
para `raw_ptr` (estilo de `touch_event_converter_evdev.h`, sem
mudança de comportamento). Posição em SERIES: logo após
`cros/0018` (só ele toca nesses arquivos).
Falta escrever (originais AuraDE entre parênteses):
- `cros/0033` (AUR 0033): `org.cros.HostBridge.Packages` → NotSupported (stub MVP).
- `cros/0035` (AUR 0035): paleta/tipo Cros (`font_family_cros_*`).
- `cros/0096` (AUR 0096): about + wallpapers Cros (sem pacman/Arch).
- `cros/0129` (AUR 0129): instalar apps via HostBridge.Packages (stub MVP).
- `cros/0139` (AUR 0139): marca AuraDE → Cros nos .grd/.grdp.
- `cros/0140` (AUR 0140): regenerar os .xtb para a marca Cros.
- Remover as entradas `0032`/`0034` de `.brand-gate-ignore` quando os hunks
  pacman (SOLTAR) saírem no rebase.
- Responder as 8 perguntas abertas acima (vão para o lote rebase).



## Bluebird pilot round 2 (device: Chromebook Bluebird, Void glibc+runit)

Feito: `cros/0020` (novo, sem original): áudio PipeWire por padrão nas
contas locais — `CrasAudioClient::Initialize` prefere
`PipeWireCrasAudioClient` quando `--cros-enable-local-accounts` está
presente (o check `!IsRunningOnChromeOS()` do `InitializeFake` nunca
dispara: o runtime é forçado true pelo NEO 0014). Sem isso o Ash usa
o `CrasAudioClientImpl` contra um CRAS inexistente e o slider/volume
somem. Posição em SERIES: fim (após `aurade/0023`, único toque prévio
no arquivo). Par séance: `cros-session` garante o stack PipeWire
(`cros-audio ensure`) antes do Ash.
Feito: `cros/0021` (novo, sem original): Terminal sem NO_NEW_PRIVS nas
contas locais — `ProcessProxy::LaunchProcess` permite novos
privilégios com `--cros-enable-local-accounts` (o check
`!IsRunningOnChromeOS()` nunca dispara: runtime forçado true pelo
NEO 0014). Sem isso `sudo` no Cros Terminal falha com "no new
privileges flag is set". Posição em SERIES: fim (após `aurade/0012`,
único toque prévio no arquivo).
Feito: `cros/0022` (novo, sem original): Files nas pastas reais —
`IsCrosLocalAccountMode` passa a depender só do
`--cros-enable-local-accounts` (o check `!IsRunningOnChromeOS()`
nunca dispara: runtime forçado true pelo NEO 0014), o que ativa o
"My files" = $HOME já existente; `GetOverriddenDownloadsFolder`
ganha o ramo local-account para o XDG_DOWNLOAD_DIR (espelha
`GetDefaultDownloadDirectoryForLinuxChromeOS`, cujo CHECK impede
chamá-lo); capturas de tela vão para XDG_PICTURES_DIR/Screenshots
(`ChromeCaptureModeDelegate`, pré-criado pela sessão). Posição em
SERIES: fim (após `aurade/0001`/`0013`, toques prévios no path_util).
Revisão fix-myfiles: `base::GetHomeDir` mente `/` com o runtime forçado
(NEO 0014), então o mount era `/` e colidia com os mounts de sistema —
agora honra $HOME com o switch da sessão; `MountDownloadsVolume` não
dá mais CHECK: degrada para o MyFiles do perfil com LOG(ERROR).
Feito: `cros/0023` (novo, sem original): scroll do mouse no fallback
evdev — `EventConverterEvdevImpl` (que atende mouses com
USE_EVDEV_GESTURES=false) converte REL_WHEEL/REL_HWHEEL e as
variantes HI_RES em `DispatchMouseWheelEvent` (53px/notch,
120 ticks/notch; horizontal negado como libinput/Wayland). Sem isso
o ponteiro move mas a roda não rola. Posição em SERIES: fim (nenhum
toque prévio nos arquivos).
Feito: `cros/0025` (novo, sem original): a tecla Overview do top-row
volta a alternar o overview — religa `VKEY_MEDIA_LAUNCH_APP1` +
`EF_NONE` a `kToggleOverview` (o `aurade/0006` removeu o binding ao
dar Super ao overview no desktop; num Chromebook a tecla física
manda MEDIA_LAUNCH_APP1). Back/refresh/fullscreen/brightness/volume
já estavam ligados; Search chega como BROWSER_SEARCH pelo rewriter.
Posição em SERIES: fim (após `aurade/0006`, único toque prévio).
Feito: `cros/0026` (novo; cobre o backlog "cros/0019 esconder Play
Store/ARC" — o número 0019 já era do libinput): sem loja/navegador
próprios — pins padrão viram Files/Terminal/Settings; migração
`cros-default` despinna Chrome/Play Store/Mall/Google Apps em perfis
existentes e pula EnsureChromePinned + pins Gemini/NB/Mall; Mall
desabilitado (`IsAppEnabled`); launcher esconde kChromeAppId,
Play Store e Mall; `CrosBrowserService::OpenURL` manda http(s) ao
`platform_util::OpenExternal` (xdg-open no host), file:// segue no
motor. Settings da Play Store já era gated por IsArcAllowed.
Posição em SERIES: fim (após `aurade/0136`, único toque prévio).
Par séance: `cros-open-url` roteia http(s) via xdg-open; o
cros-browser.desktop sai do cros-session.
Revisão fix-myfiles: sem o pin do Chrome,
`InsertPinsAfterChromeAndBeforeFirstPinnedApp` dava CHECK em ordinal
inválido — agora ancora antes do primeiro pin (ou ordinal inicial com
a shelf vazia); o CHECK virou gated para não-Cros.
Feito: `cros/0027` (novo, sem original): nome de exibição das contas
locais — `EnsureUsersLoaded` preenche `display_name` com o GECOS
(primeiro campo, fallback login) quando não há nome persistido; o
id interno USER@local.cros segue intacto. Cobre login/lock/quick
settings/Settings (todos leem `User::GetDisplayName`); in-memory,
então GECOS novo aparece no próximo login. Posição em SERIES: fim
(após `aurade/0001`, único toque prévio).
## Bluebird pilot round 3 (device: Chromebook Bluebird, Void glibc+runit)

Feito: `cros/0028` (novo, sem original): escrita no Files shell —
verbos de porta `createFile`/`createDirectory`/`rename`
(exclusivos: nome tomado devolve `already-exists`, código novo) com
implementações mock + `ChromeOsBackend` + fake e casos de contrato
`mutate` (oito, ambos os backends); shell ganha botões New file/New
folder, diálogo de nome, clipboard (Ctrl+C/X/V), Delete para o trash,
F2 rename, Enter/duplo-clique abrindo com a task padrão; volumes
read-only desabilitam a criação. Copy/move/paste reutilizam o
`startIo` existente (sem verbo novo). Posição em SERIES: fim (após
`aurade/0088`, dono do shell).
Feito: `cros/0029` (novo, sem original): volumes `local_root`
ligados — `RegisterCrosLocalRootVolumes` estava morto-gated em
`!IsRunningOnChromeOS()` (runtime forçado true pelo NEO 0014); o
switch `--cros-enable-local-accounts` sozinho seleciona o modo
local agora, então Computer/Home/Desktop/... montam. Posição em
SERIES: fim (após `aurade/0013` + `cros/0022`, toques prévios).
Feito: `cros/0030` (novo, sem original): apps XDG no launcher —
`PublisherHostImpl::Initialize` cria o `XdgDesktopAppPublisher` no
login das contas locais (antes só lazy no window tracker: launcher
sempre vazio); filtra não-aplicações e ocultos (`Type`,
`NoDisplay`/`Hidden`); `LoadIcon` resolve PNG em hicolor/pixmaps
fora da UI thread com fallback ao ícone padrão; launch com o env
do A1; log INFO com a contagem publicada. Posição em SERIES: fim
(após `neolacros/0007` + `cros/0010`, toques prévios).
Feito: `cros/0031` (novo, sem original): env dos apps lançados pelo
Terminal — `ProcessProxy::LaunchProcess` nas contas locais fixa
`WAYLAND_DISPLAY` no socket do exo (switch, fallback
`EXO_WAYLAND_DISPLAY`, fallback `exo-wayland-0`), `DISPLAY` do
satélite, `XDG_SESSION_TYPE=wayland` e os cinco defaults de toolkit
só-quando-ausentes (gêmeo da tabela do publisher 0030). Sem isso
apps abriam no compositor errado (aninhado) ou em display nenhum
(device). Posição em SERIES: fim (após `aurade/0012` + `cros/0021`).
Feito: `cros/0032` (novo, sem original): socket exo sem grupo
`wayland` — o WARNING some nas contas locais (VLOG; sessão
monousuário não precisa do grupo) e a tolerância EPERM do chown
passa a valer com o switch da sessão (o check de runtime é morto:
forçado true). Posição em SERIES: fim (após `neolacros/0001+0002`,
`cros/0010`, `aurade/0018+0117`, toques prévios no server.cc).
Feito: `cros/0033` (novo, sem original): crash ao apertar Super/
Search sem IME inicializado — `GetFocusedTextInputClient` (cópias em
`quick_insert_caps_lock_bubble_controller.cc` e
`quick_insert_controller.cc`) desreferenciava `IMEBridge::Get()`
nulo; SEGV_MAPERR no desktop, antes de qualquer campo de texto
focar. Null-check nos dois sítios. Incidental à verificação do
item B (launcher por teclado). Posição em SERIES: fim.
Feito: `cros/0034` (novo, sem original): drop interno no shell do
Files — `aurade/0154` só exportava drag para outras janelas; sem
handler de drop, arrastar para uma pasta na mesma janela não movia
nada. `FileList` ganha dragover/dragleave/drop/dragend sobre linhas
de pasta (marker `fs/tag`, highlight, `dropEffect=move`) e a opção
`onDropOnFolder`; o shell move via `runIo('move', …)` existente
(mesmo caminho do Ctrl+X/colar), com guarda de volume read-only.
Posição em SERIES: fim.
Removido no L6b: `aurade/0076`–`0089` (o redesenho do Files: CSS da
shell, árvore `cros/` inteira 0077–0087, a montagem `#cros-shell` sobre
a stock em 0088 e o CSP loopback do serviço em 0089), `aurade/0154`
(drag-out das linhas do redesenho), `cros/0028` (write-ops do backend
do redesenho) e `cros/0034` (drop interno do redesenho). Files volta a
ser a UI stock do Chromium 160 com as melhorias `aurade/0039`–`0075`
visíveis; volumes locais (`aurade/0013`, `cros/0022`, `cros/0029`)
intactos. Os arquivos dos patches saíram do repo (histórico git
preserva); as linhas completas seguem em `Labs/aurade/patches/`.
Feito no L6b (item 1): `cros/0035` (novo): as strings do toast de
desfazer rename (`aurade/0069`) existiam no .grdp mas nunca foram
exportadas via `SET_STRING` — o primeiro rename na UI stock morria num
diálogo de asserção "Could not find value for CROS_RENAME_UNDO_TOAST".
`cros/0036` (novo): "Abrir com" na stock via AppService — o publisher
XDG publica intent filters do `MimeType=` das .desktop e implementa
`LaunchAppWithIntent` (substituições %f/%u/%i/%c/%k do Exec, ambiente
do `cros/0031`); `app_service_file_tasks` aceita `kRemote` com prefixo
`xdg:` como tarefa Crostini; sem default do Chromium, `file_tasks`
honra o default do `mimeapps.list` da distro. `cros/0038` (novo):
volumes locais marcados non-watchable nas contas locais — o watcher
de diretório nunca entrega eventos para esses mounts sobrepostos e a
lista ficava stale após colar/excluir; assim o DirectoryModel rescana
ao fim das IO tasks.
Feito no L6b (item 2): `cros/0037` (novo): matching janela→app XDG
para a shelf — o publisher resolve app_id/startup_id contra desktop
id, `StartupWMClass` e basename do Exec (flatpak-aware), exato e depois
case-insensitive, com fallback no último componente do app_id
reverse-DNS; usado tanto no `OnWindowVisibilityChanged` quanto no
`GetShelfAppId` do tracker (instância e item concordam). Conceito do
matching do AuraDE Labs `0021` adaptado aos ids do exo.
Feito no L6b (item 3, lado shell): `cros/0039` (novo):
`RegisterCrosLocalRootVolumes` registrava pastas inglesas fixas
($HOME/Desktop etc.) — o backend local criava esses diretórios na
subida, ressuscitando o que a sessão limpou. Agora registra os
diretórios XDG resolvidos do user-dirs.dirs (nomes localizados,
caminhos absolutos fora do $HOME) e nada quando a chave não está no
arquivo.
Feito no L6b (item 3, lado shell): `cros/0040` (novo): em
`GetOverriddenDownloadsFolder` o branch XDG do `cros/0022` ficava
depois do branch de mount registrado — como `MountDownloadsVolume`
registra o MyFiles sob o nome "Downloads", o branch XDG nunca
rodava e Downloads era sempre $HOME/Downloads (recriado na subida
pelo DownloadPrefs). Ordem invertida no modo de contas locais.
