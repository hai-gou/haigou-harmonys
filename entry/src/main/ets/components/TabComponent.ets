import CartView from "./CartView";
import IndexView from "./IndexView";
import KindsView from "./KindsView";
import MeView from "./MeView";

@ComponentV2
export default struct TabComponent{
  @Local tabController: TabsController = new TabsController();
  @Consumer("currentIndex") selectIndex: number = 0;

  @Builder
  tabBar(name: string, icon: string, index: number) {
    Column() {
      Image($r("app.media." + (this.selectIndex === index ? icon + "_active" : icon)))
        .width(24)
        .objectFit(ImageFit.Contain)
      Text(name)
        .margin({ top: 5 })
        .fontColor(this.selectIndex === index ? "red" : "black")
        .fontWeight(500)
        .fontSize("10fp")
        .lineHeight("14fp")
        .textAlign(TextAlign.Center)
    }.width("100%")
    .height("100%")
    .justifyContent(FlexAlign.Center)
  }

    build(){
      Column(){
        Tabs({ barPosition: BarPosition.End, controller: this.tabController,index:this.selectIndex }) {
          TabContent() {
              IndexView({tabsController:this.tabController})
          }.tabBar(this.tabBar("首页", "home", 0))
          TabContent() {
              KindsView({tabsController:this.tabController})
          }.tabBar(this.tabBar("分类", "kind", 1))

          TabContent() {
              CartView()
          }.tabBar(this.tabBar("购物车", "cart", 2))

          TabContent() {
              MeView()
          }.tabBar(this.tabBar("我的", "user", 3))
        }.onChange((value: number) => {
          this.selectIndex=value;
        }).height("100%")
        .vertical(false)
      }.backgroundColor("#eee")
      .width("100%")
      .height("100%")
      .expandSafeArea([],[SafeAreaEdge.BOTTOM])
    }
}