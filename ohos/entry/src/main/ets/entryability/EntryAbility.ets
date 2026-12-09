import { AbilityConstant, ConfigurationConstant, Want } from '@kit.AbilityKit';
import {
  FlutterAbility,
  FlutterEngine,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos';
import { picker } from '@kit.CoreFileKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { GeneratedPluginRegistrant } from '../plugins/GeneratedPluginRegistrant';

const CHANNEL = 'markdown_studio/platform';

class PlatformHandler implements MethodCallHandler {
  private ability: EntryAbility;

  constructor(ability: EntryAbility) {
    this.ability = ability;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'setColorMode':
        this.setColorMode(call.args as string);
        result.success(null);
        break;
      case 'takeInitialUri':
        result.success(this.ability.takeInitialUri());
        break;
      case 'pickSaveUri':
        this.pickSaveUri(call.args as string, result);
        break;
      default:
        result.notImplemented();
    }
  }

  /// 'light', 'dark' or 'system' (follow HarmonyOS). The title bar follows.
  private setColorMode(mode: string): void {
    this.ability.context.getApplicationContext().setColorMode(
      mode === 'light' ? ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT
        : mode === 'dark' ? ConfigurationConstant.ColorMode.COLOR_MODE_DARK
        : ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
  }

  /// Shows the system Save as dialog for [fileName] and returns the chosen URI, or null.
  private pickSaveUri(fileName: string, result: MethodResult): void {
    const options = new picker.DocumentSaveOptions();
    options.newFileNames = [fileName];
    new picker.DocumentViewPicker(this.ability.context).save(options)
      .then((uris: Array<string>) => result.success(uris.length > 0 ? uris[0] : null))
      .catch((e: BusinessError) => result.error('pickSaveUri', e.message, null));
  }
}

export default class EntryAbility extends FlutterAbility {
  private channel: MethodChannel | null = null;
  // A cold start from Open with delivers the file before Dart listens, so Dart asks for it.
  private initialUri: string | null = null;

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.initialUri = EntryAbility.fileUriOf(want);
    super.onCreate(want, launchParam);
  }

  onNewWant(want: Want, launchParams: AbilityConstant.LaunchParam): void {
    super.onNewWant(want, launchParams);
    const uri = EntryAbility.fileUriOf(want);
    if (uri !== null) {
      this.channel?.invokeMethod('openWith', uri);
    }
  }

  configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    GeneratedPluginRegistrant.registerWith(flutterEngine)
    this.channel = new MethodChannel(flutterEngine.getDartExecutor(), CHANNEL);
    this.channel.setMethodCallHandler(new PlatformHandler(this));
  }

  takeInitialUri(): string | null {
    const uri = this.initialUri;
    this.initialUri = null;
    return uri;
  }

  private static fileUriOf(want: Want): string | null {
    return want.uri !== undefined && want.uri.length > 0 ? want.uri : null;
  }
}
