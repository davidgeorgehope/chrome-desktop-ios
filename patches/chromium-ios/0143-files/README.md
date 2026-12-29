iOS Views: no-op HidService on iOS

Apply after 0142.

Crash: chrome_views_ios-2026-12-21-212137.ips (Dec 21 9:21 PM ET). Opening
Facebook aborted the app: EXC_CRASH/SIGABRT from DCHECK(hid_service_) in
HidManagerImpl::HidManagerImpl() (services/device/hid/hid_manager_impl.cc:35).
HidService::Create() has no iOS backend and returned nullptr. The build is
non-official Release, so DCHECKs are fatal.

Changes
- services/device/hid/hid_service.cc: add HidServiceIos, a no-op HidService
  (constructor calls FirstEnumerationComplete() so GetDevices() returns an
  empty list; Connect() calls back with nullptr). HidService::Create() returns
  it under BUILDFLAG(IS_IOS). This covers every BindHidManager caller
  (WebHID, chrome.hid, HID chooser, FIDO).
- content/browser/browser_interface_binders.cc: guard the dedicated-worker and
  service-worker blink::mojom::HidService binders with #if !BUILDFLAG(IS_IOS),
  matching the existing frame-level guard.
