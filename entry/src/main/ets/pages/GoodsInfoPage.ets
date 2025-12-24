import GoodsItem from '../components/GoodsItem';
import GoodsSelect from '../components/GoodsSelect';
import { IGoodsItem } from '../model/CityModel';
import api from "../api/api";
import { AxiosResponse } from '@ohos/axios';
import { MainModel } from '../model/MainModel';
import { PersistenceV2 } from '@kit.ArkUI';

interface  IShoppingData{
  userid:string;
  proid:string;
  num:number;
}
@Builder
function GoodsInfoPageBuilder() {
  GoodsInfoPage()
}

@Extend(Row)
function goodsShowItem() {
  .width("90%")
  .borderRadius(10)
  .margin({ top: 10, bottom: 10 })
  .backgroundColor("#FFF")
}

@Entry
@ComponentV2
struct GoodsInfoPage {
  @Local navPathStack: NavPathStack = new NavPathStack();
  @Consumer() navBool: boolean = false;
  @Consumer() currentIndex: number = 0;
  @Local selectIndex: number = 0;
  @Local swiperIndex: number = 0;
  @Local rating: number = 4.5;
  @Local mainMode: MainModel = PersistenceV2.connect(MainModel, () => new MainModel("", "", ""))!;
  @Local goodsInfo: IGoodsItem = {
    banners: [],
    proid: "",
    category: "",
    brand: "",
    proname: "",
    originprice: 0,
    sales: 0,
    stock: 0,
    desc: "",
    issale: 0,
    isrecommend: 0,
    discount: 0,
    isseckill: 0,
    img1: "",
    img2: "",
    img3: "",
    img4: ""
  }

  @Builder
  titleBar() {
    Row() {
      List({ space: 4 }) {
        ForEach(["商品", "评价", "详情", "推荐"], (item: string, index: number) => {
          ListItem() {
            Column() {
              Text(item)
                .fontSize(20)
                .fontWeight(600)
                .outlineWidth({ bottom: this.selectIndex === index ? 3 : 0 })
                .outlineColor({ bottom: "#F00" })
                .outlineStyle({ bottom: OutlineStyle.SOLID })
                .padding({ bottom: 5 })
                .onClick(() => {
                  this.selectIndex = index;
                })
                .margin({ left: 20, top: 17 })
            }
          }
        })
      }.listDirection(Axis.Horizontal)

      Image($r("app.media.share")).width(30)
        .margin({ left: 25 })
    }
  }

  @Builder
  footBar() {
    Row() {
      Column() {
        Image($r("app.media.chat")).width(20)
        Text("客服").fontSize(14).margin({ top: 5 })
      }

      Column() {
        Image($r("app.media.cart")).width(20)
        Text("购物车").fontSize(14).margin({ top: 5 })
      }.onClick(() => {
        while (this.navPathStack.getAllPathName().length > 0) {
          this.navPathStack.pop()
        }
        this.currentIndex = 2;
        this.navBool = false;
      })

      Column() {
        Button("加入购物车").backgroundColor("#d4237a").fontColor("#FFF").onClick(() => {
          if (!this.mainMode.token) {
            this.navPathStack.pushPath({ name: "login" })
            return;
          }

          api.post("/api/cart/add",{userid:this.mainMode.userId,proid:this.goodsInfo.proid,num:1} as IShoppingData,{headers:{token:this.mainMode.token}}).then((res:AxiosResponse)=>{
            if(res.data.code==="200"){
              while (this.navPathStack.getAllPathName().length > 0) {
                this.navPathStack.pop()
              }
              this.currentIndex = 2;
              this.navBool = false;
            }
          })

        })

      }

      Column() {
        Button("立即购买").backgroundColor("#ffcc00").fontColor("#FFF")
      }
    }.height(60)
    .width("100%")
    .backgroundColor("#eee")
    .justifyContent(FlexAlign.SpaceAround)
  }

  @Local goodsList: IGoodsItem[] = [];

  aboutToAppear(): void {
    api.get("/api/pro/seckilllist?count=1&limitNum=6").then((res: AxiosResponse) => {
      this.goodsList = res.data.data;
    })
  }

  build() {
    NavDestination() {
      List() {
        ListItemGroup({ footer: this.footBar() }) {
          ListItem() {
            Column() {
              Stack({ alignContent: Alignment.BottomEnd }) {
                Swiper() {
                  ForEach([this.goodsInfo.img1, this.goodsInfo.img2, this.goodsInfo.img3, this.goodsInfo.img4],
                    (item: string) => {
                      Image(item).width("100%").height(300)
                    })
                }.onChange((index: number) => {
                  this.swiperIndex = index;
                })

                Text((this.swiperIndex + 1) + "/4")
                  .width(60)
                  .height(30)
                  .backgroundColor("#eee")
                  .textAlign(TextAlign.Center)
                  .borderRadius(15)
                  .offset({ right: 25, bottom: 30 })
              }

              // 商品名称和价格
              Row() {
                Column() {
                  Row() {
                    Text(this.goodsInfo.proname)
                      .maxLines(2)
                      .fontSize(16)
                      .fontWeight(700)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }

                  Flex({ justifyContent: FlexAlign.Start, alignItems: ItemAlign.Center }) {
                    Text(this.goodsInfo.category).fontSize(12).fontColor("#666").margin({ right: 5 })
                    Text(this.goodsInfo.brand).fontSize(12).fontSize("#666")
                  }.margin({ top: 5 })

                  Flex({ justifyContent: FlexAlign.SpaceBetween }) {
                    Text("￥" + this.goodsInfo.originprice).fontColor("#F00").fontSize(22)
                    Text("已售" + this.goodsInfo.sales).fontSize(14).fontColor("#999")
                  }.margin({ top: 5 })
                }.padding(10)
              }.goodsShowItem()


              //   商品优惠政策
              Row() {
                Column() {
                  Text("优惠").fontSize(20).fontWeight(700).width("100%").textAlign(TextAlign.Start)
                }.width("15%").justifyContent(FlexAlign.Start).margin({ left: 10, top: 15 }).height("100%")

                Column() {
                  Row() {
                    Text("满300元、50元、2000元即可享受优惠").fontSize(12)
                  }

                  Row() {
                    Text("购买立享一件赠品（赠完即至）").fontSize(12)
                  }

                  Row() {
                    Text("特价品，购买1-5件时可以享受单价￥2优惠").fontSize(12)
                  }
                }.justifyContent(FlexAlign.SpaceEvenly)
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 5 })
                .height("100%")
              }.goodsShowItem()
              .height(80)


              //   商品选择
              Row() {
                Column() {
                  GoodsSelect({ title: "选择" }) {
                    Text(`${this.goodsInfo.category}分类下${this.goodsInfo.brand}商品一件，共1件`)
                      .fontSize(14)
                      .width("100%")
                      .textAlign(TextAlign.Start)
                  }

                  GoodsSelect({ title: "配送" }) {
                    Flex({
                      direction: FlexDirection.Row,
                      justifyContent: FlexAlign.SpaceBetween,
                      alignContent: FlexAlign.Center
                    }) {
                      Text("23点前下单，预计后台送达").fontSize(14)
                      Image($r("app.media.arrowRight")).width(25)
                    }.width("100%")
                  }

                  GoodsSelect({ title: "服务" }) {
                    Grid() {
                      ForEach(["30天无理由退货", "店铺发货&售后", "破损包退换", "闪电退款"], (item: string) => {
                        GridItem() {
                          Flex({ direction: FlexDirection.Row, justifyContent: FlexAlign.Start }) {
                            Image($r("app.media.success_icon")).width(20)
                            Text(item).fontSize(14).margin({ left: 2 })
                          }
                        }
                      })
                    }.columnsTemplate("1fr 1fr")
                    .columnsGap(5)
                    .rowsGap(5)
                  }
                }.padding(10)
              }.goodsShowItem()
              .height(120)


              //  评价
              Row() {
                Column() {
                  Flex({ direction: FlexDirection.Row, justifyContent: FlexAlign.SpaceBetween }) {
                    Text("评价").fontSize(25).fontWeight(700)
                    Row() {
                      Text("好评度98%")
                      Image($r("app.media.arrowRight")).width(25)
                    }
                  }

                  Flex({ direction: FlexDirection.Row, wrap: FlexWrap.Wrap }) {
                    ForEach(["质量好(199)", "性价比高(165)", "体验不错(100)", "物流快捷(68)", "值得推荐(200)"],
                      (item: string) => {
                        Text(item)
                          .backgroundColor("#FEE")
                          .borderRadius(10)
                          .margin(5)
                          .padding(8)
                          .fontSize(12)
                      })
                  }.margin({ top: 10 })

                  List() {
                    ListItem() {
                    }

                    ListItem() {
                      Column() {
                        Flex({ direction: FlexDirection.Row, justifyContent: FlexAlign.SpaceBetween }) {
                          Row() {
                            Image($r("app.media.searchIcon")).width(20)
                            Text("热*****难")
                            Rating({ rating: this.rating, indicator: false })
                              .stars(5)
                              .stepSize(0.5)
                              .width(80)
                          }

                          Column() {
                            Text("2025/11/18")
                          }
                        }

                        Text("性价比超高，这个价格能买到这么好的商品，真是物超所值!下单后很快就收到了商品，物流速度令人满意，值得推荐!遇到问题时，客服迅速响应并妥善处理，让我感受到了优质的售后服..")
                          .margin({ top: 20, bottom: 20 })
                          .fontSize(12)
                          .maxLines(3)
                          .textOverflow({ overflow: TextOverflow.Ellipsis })
                        Flex({ direction: FlexDirection.Row, wrap: FlexWrap.Wrap }) {
                          Image(this.goodsInfo.img1).width(60).height(120)
                        }
                      }.margin({ top: 15 })
                    }
                  }.divider({
                    strokeWidth: 1,
                    color: "#eee"
                  }).margin({ top: 10 })
                }
              }.goodsShowItem()
              .padding(10)

              Row() {
                Column() {
                  Row() {
                    Text("为你推荐").fontSize(25).fontWeight(700).width("100%").textAlign(TextAlign.Center)
                  }

                  Grid() {
                    ForEach(this.goodsList, (item: IGoodsItem) => {
                      GridItem() {
                        GoodsItem({ goods: item })
                      }
                    })
                  }.columnsTemplate("1fr 1fr 1fr")
                  .columnsGap(10)
                  .rowsGap(10)
                }.padding(20)
              }.goodsShowItem()
            }.backgroundColor("#eee")
          }
        }
      }.sticky(StickyStyle.Footer)
    }.onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack;
      const paramList: string[] = this.navPathStack.getParamByName("goodsInfo") as string[];
      this.goodsInfo = JSON.parse(paramList[paramList.length-1]);
    }).onBackPressed(() => {
      this.navPathStack.pop();
      if (this.navPathStack.getAllPathName().length === 0) {
        this.navBool = false;
      }
      return true;
    }).title(this.titleBar())
  }
}
