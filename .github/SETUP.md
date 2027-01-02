## Install Godot

- [Install Godot](https://store.steampowered.com/app/404790/Godot_Engine/)
- [Install Android Studio](https://developer.android.com/studio) 
- [Install Temurin 17 (LTS) or later](https://adoptium.net/)
- [Create a debug.keystore (you might have one already)](https://docs.godotengine.org/en/stable/getting_started/workflow/export/exporting_for_android.html#create-a-debug-keystore)
- Go to the Editor Settings --> Android and put the information in
- Go to Project --> Export --> Android (Runnable) and update some information:
    - Version code and Name
    - Unique Name: rocks.poopjournal.pimplepopper
    - Name: Pimple Popper
    - Launcer Icons: Main 192 X 1092: res://icon.png
    - User Data Backup: Allow: On
    - Permissions: Access Network State & Internet
- Click on export project and you are done   

These steps should work on Linux, Windows and macOS.

## Export Android Build

- Download the export templates for the version of Godot that is used (e.g.3.3.3) (Projects → Exports)
![exports](https://user-images.githubusercontent.com/15004217/149666307-6f085e98-0372-4c94-84c0-d0473fcd63ed.jpg)
- In Version → Code you must increase the value by one each time you successfully upload a new version of the game

## Automatic Android builds

Every pull request is built by [ci.yml](workflows/ci.yml). Open the run under Actions and download the files under Artifacts:

- `PimplePopper-debug-apk`: for testing on a device. It installs next to the store version as "Pimple Popper Debug". Every run uses a new key, so uninstall the previous debug build first. Play Games and purchases do not work in it.
- `PimplePopper-release-unsigned-aab`: has to be signed before it can be uploaded to Google Play.

The export settings for these builds, including version code and name, are in [android/export_presets.cfg](android/export_presets.cfg).

## Translations

Translations are stored in ```assets/i18n```. Users can contribute them on Crowdin.  
The ```translation.csv``` file holds all keys and values. More details may be found [here](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_translations.html).

## Yodo1 MAS (ads)

The ads are on in the automatic builds. To build without them, set `plugins/GodotYodo1Mas=false` in [android/export_presets.cfg](android/export_presets.cfg).

- The SDK version and its Maven repositories are in [Yodo1Mas.gdap](../android/plugins/Yodo1Mas.gdap). When you raise the version, compare the repositories with the [integration guide](https://developers.yodo1.com/docs/sdk/guides/android/integration/).
- `GodotYodo1Mas.2.0.0-patched.aar` is the [official plugin](https://github.com/yodo1mas/Godot) plus one empty method, `onMasInitSuccessful(Yodo1MasSdkConfiguration)`, in the class `GodotYodo1Mas$1`. SDK 4.14 and later call it, and the app crashes without it. Check the plugin again when you raise the SDK version.
- The app key is set in `singleton/yodo.tscn`.
- The SDK needs Godot 3.6.2 or later. Google Play needs 3.6.3, because updates must target Android 16 (API level 36). After an update of Godot, install the Android build template again.

Yodo1 may be en- or disabled in the build settings of the editor:  
![ads](https://user-images.githubusercontent.com/15004217/220143947-77f23523-611d-45b9-89c0-b6eb010fd8e6.PNG)
