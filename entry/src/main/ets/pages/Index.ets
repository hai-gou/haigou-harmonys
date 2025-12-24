import TabComponent from '../components/TabComponent';
import { IndexModel } from '../model/CityModel';
import { PersistenceV2 } from '@kit.ArkUI';

@Builder
function IndexBuilder() {
  Index()
}
// AppStorage.setOrCreate("city","北京")
// AppStorage.setOrCreate("userName","嗨购用户")
@Entry
@ComponentV2
struct Index {
  @Provider() navPathStack: NavPathStack = new NavPathStack();
  @Provider() currentIndex: number = 0;
  @Provider() navBool:boolean=false;
  @Provider() indexModel:IndexModel=PersistenceV2.connect(IndexModel,()=>new IndexModel("北京","未登录"))!;
  aboutToAppear(): void {
  }
  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Navigation(this.navPathStack) {

      }
      .width("100%")
      .height("100%")
      .mode(NavigationMode.Stack)
      .hideTitleBar(true)
      .hideToolBar(true)
      .flexGrow(1)

      if(!this.navBool) TabComponent()
    }.width("100%")
    .height("100%")
  }

}