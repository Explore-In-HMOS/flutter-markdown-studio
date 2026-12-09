import { common } from '@kit.AbilityKit';
import { FlutterPage } from '@ohos/flutter_ohos';

const EVENT_BACK_PRESS = 'EVENT_BACK_PRESS';

@Entry({ useSharedStorage: true })
@Component
struct Index {
  @LocalStorageLink('viewId') viewId: string = '';

  build() {
    Column() {
      FlutterPage({ viewId: this.viewId, splashScreenView: this.splash })
    }
  }

  // Shown until Flutter draws its first frame: the launch screen again, so
  // no plain window flashes between the start window and the app.
  @Builder
  splash() {
    Stack() {
      Image($r('app.media.start_window_icon')).width('384px').height('384px')
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.start_window_background'))
  }

  onBackPress(): boolean {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
    context.eventHub.emit(EVENT_BACK_PRESS);
    return true;
  }
}
