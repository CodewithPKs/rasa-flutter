{{flutter_js}}
{{flutter_build_config}}

// Starts the app, then fades out the mark that index.html shows while the
// files load.
_flutter.loader.load({
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine();
    await appRunner.runApp();
    const loading = document.getElementById('loading');
    if (loading) {
      loading.classList.add('done');
      setTimeout(function () { loading.remove(); }, 400);
    }
  },
});
