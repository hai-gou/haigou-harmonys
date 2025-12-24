import { MainModel } from '../model/MainModel';
import { UserSettingItem } from '../model/SettingModel';
import { LevelMode, PersistenceV2, promptAction, PromptAction } from '@kit.ArkUI';
// import {promptAction} from ""
@Builder
function SettingPageBuilder() {
  SettingPage()
}

@Entry
@ComponentV2
struct SettingPage {
  @Local customDialogId:number=0;
  @Local navPathStack:NavPathStack=new NavPathStack();
  @Consumer() navBool:boolean=false;
  @Local list:UserSettingItem[]=[];
  @Local mainModel:MainModel=PersistenceV2.connect(MainModel,()=>new MainModel("","",""))!;
  @Builder titleBar(){
    Column(){
      Text("账号设置").fontSize(25).fontWeight(600)
        .lineHeight(40).margin({top:10})
    }.width("80%")
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
  @Builder setListItemContent(item:UserSettingItem){
    Row(){
      Column(){
        Text(item.leftText).width("100%").textAlign(TextAlign.Start)
          .fontSize(16)
      }.width("50%")
      .padding({left:20})
      Flex({direction:FlexDirection.Row,justifyContent:FlexAlign.End,alignItems:ItemAlign.Center}){
        Text(item.rightText).fontSize(16)
        Image($r("app.media.arrowRight")).width(30).margin({left:5})
      }.width("50%")
      .padding({right:10})
    }
    .width("100%")
    .justifyContent(FlexAlign.SpaceBetween)
    .onClick(()=>{
      item.action(item);
    })
  }
  @Builder customDialogBuilder(uiContext: UIContext) {
  Column() {
    Text('是否退出登录').fontSize(20).height(100)
    Row() {
      Button("确定").onClick(() => {
        this.mainModel.userName="未登录";
        this.mainModel.token="";
        this.mainModel.userId="";
        uiContext.getPromptAction().closeCustomDialog(this.customDialogId);
        this.navBool=false;
        this.navPathStack.pop()
      })
      Blank().width(50)
      Button("取消").onClick(() => {
        uiContext.getPromptAction().closeCustomDialog(this.customDialogId);
      })
    }
  }.padding(20)
}
  aboutToAppear(): void {
    this.list.push(...[
      new UserSettingItem("收货地址管理",(item:UserSettingItem)=>{
        // TODO: 实现收货地址管理
      },"管理我的地址"),
      new UserSettingItem("修改登录密码",(item:UserSettingItem)=>{
        // TODO: 实现修改密码
      }),
      new UserSettingItem("绑定用户名",(item:UserSettingItem)=>{
        // TODO: 实现绑定用户名
      }),
      new UserSettingItem("绑定邮箱",(item:UserSettingItem)=>{
        // TODO: 实现绑定邮箱
      }),
      new UserSettingItem("联系客服",(item:UserSettingItem)=>{
        // TODO: 实现联系客服
      },"及时解答用户疑惑"),
    ])
  }
  build() {
    NavDestination(){
      Column(){
        List(){
          ForEach(this.list.slice(0,1),(item:UserSettingItem)=>{
            ListItem(){
              this.setListItemContent(item)
            }.height(50)
            .width("100%")
            .backgroundColor("white")
          })
        }.margin({top:10})
        .width("100%")

        List(){
          ForEach(this.list.slice(1,4),(item:UserSettingItem)=>{
            ListItem(){
              this.setListItemContent(item);
            }.height(50)
            .width("100%")
            .backgroundColor("white")
          })
        }.margin({top:10})
        .divider({
          strokeWidth:1,
        })

        List(){
          ForEach(this.list.slice(4),(item:UserSettingItem)=>{
            ListItem(){
              this.setListItemContent(item);
            }.height(50)
            .width("100%")
            .backgroundColor("white")
          })
        }.margin({top:10})

      }.width("100%")
      .height("100%")
      .backgroundColor("#EEE")

    if(this.mainModel.token){
      Row(){
        Column(){
          Text("退出登录")
            .onClick(()=>{
              this.getUIContext().getPromptAction().openCustomDialog({
                builder:()=>{
                  this.customDialogBuilder(this.getUIContext())
                },
                levelMode: LevelMode.EMBEDDED
              }).then((value:number)=>{
                this.customDialogId=value;
              })

            })
        }.alignItems(HorizontalAlign.Center)
        .width("100%")
      }.position({bottom:30})
      .width("100%")
    }
    
    }.onReady((context:NavDestinationContext)=>{
      this.navPathStack=context.pathStack;
    }).onBackPressed(()=>{
        this.navBool=false;
        this.navPathStack.pop();
        return true;
    }).title(this.titleBar())
  }
}