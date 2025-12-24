import { AxiosResponse } from "@ohos/axios";
import api from "../api/api"
import TimeButton from "../components/TimeButton";
interface  IRegisterData{
  tel:string;
  password:string;
  username:string;
}
@Builder function RegisterPageBuilder(){
  RegisterPage()
}
@Entry
@ComponentV2
struct RegisterPage {
  @Local navPathStack:NavPathStack=new NavPathStack();
  @Local tel: string = "";
  @Local password: string = ""
  @Local authCode:string=""
  @Local iconList: string[] = ["", "",""]
  @Local username:string=""


  @Builder titleBar(){
    Column(){
      Text("注册页面").fontSize(25).fontWeight(600)
        .lineHeight(40).margin({top:10})
    }.width("80%")
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
  build() {
    NavDestination(){
      Column() {
        Row() {
          Text("用户注册").fontSize(30).fontWeight(700)
        }.margin({ top: 200 })

        Row() {
          Text("手机号:").width(70)
          TextInput({ placeholder: "请输入手机号", text: this.tel })
            .type(InputType.PhoneNumber)
            .maxLength(11)
            .width(200)
            .onChange((value: string) => {
              this.tel = value;
              if (/^1[3-9]\d{9}$/.test(value)) {
                this.iconList[0] = "app.media.success"
              } else {
                this.iconList[0] = "app.media.error"
              }
            })
          Image($r(this.iconList[0])).width(20).margin({ left: 5 })
        }.margin({ top: 20 })
        Row() {
          Text("用户名:").width(70)
          TextInput({ placeholder: "请输入用户名", text: this.username })
            .type(InputType.Normal)
            .maxLength(20)
            .width(200)
            .onChange((value: string) => {
              this.username = value;
              if (/^[\u4e00-\u9fd5A-Za-z0-9]{2,20}$/.test(value)) {
                this.iconList[1] = "app.media.success"
              } else {
                this.iconList[1] = "app.media.error"
              }
            })
          Image($r(this.iconList[1])).width(20).margin({ left: 5 })
        }.margin({ top: 20 })
        Row() {
          Text("密码:").width(70)
          TextInput({ placeholder: "请输入密码", text: this.password })
            .type(InputType.Password)
            .maxLength(26)
            .width(200)
            .onChange((value: string) => {
              this.password = value;
              if (/^\w{6,26}$/.test(value)) {
                this.iconList[2] = "app.media.success"
              } else {
                this.iconList[2] = "app.media.error"
              }
            })
          Image($r(this.iconList[2])).width(20).margin({ left: 5 })
        }.margin({ top: 20 })

        Row() {
          Text("验证码:").width(70)
          TextInput({ placeholder: "验证码", text: this.authCode })
            .type(InputType.Normal)
            .maxLength(5)
            .width(120)
            .onChange((value: string) => {
              this.authCode = value;
            })

          TimeButton({tel:this.tel,maxTime:5,authCode:this.authCode!!})
        }.margin({top:20})

        Row(){
          Button("注册").onClick(()=>{
              api.post("/api/user/dofinishregister",{tel:this.tel,password:this.password,username:this.username} as IRegisterData).then((res:AxiosResponse)=>{
                // console.log("xietian",JSON.stringify(res.data))
                if(res.data.code==="200"){
                  this.navPathStack.pop();
                }
              })
          })
          Button("去登录").onClick(()=>{
            this.navPathStack.pop();
          })
        }.margin({top:60}).width("80%").justifyContent(FlexAlign.SpaceEvenly)
      }
    }.onReady((context:NavDestinationContext)=>{
      this.navPathStack=context.pathStack;
    }).title(this.titleBar())
  }
}