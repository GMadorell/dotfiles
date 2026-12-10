ObjC.import("AppKit");

function run(args) {
  const bundle = "com.github.wez.wezterm";
  const apps = $.NSRunningApplication.runningApplicationsWithBundleIdentifier(bundle);
  for (let i = 0; i < apps.count; i++) {
    const app = apps.objectAtIndex(i);
    if (!args[0] || app.processIdentifier === Number(args[0])) {
      app.activateWithOptions($.NSApplicationActivateIgnoringOtherApps);
      return;
    }
  }
  if (!args[0] && apps.count === 0) Application(bundle).launch();
}
