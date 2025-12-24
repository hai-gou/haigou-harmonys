import { AxiosResponse } from "@ohos/axios";
import  api from "../api/api";
import { util } from "@kit.ArkTS";
import { fileIo } from "@kit.CoreFileKit";
import { Context } from "@kit.AbilityKit";
import { IndexModel } from "../model/CityModel";
import { PersistenceV2 } from "@kit.ArkUI";
import { MainModel } from "../model/MainModel";

interface ILoginItem{
  loginname:string;
  password:string;
  authCode:string;
  captchaToken:string;
}
@Builder
function LoginPageBuilder() {
  LoginPage()
}

@Entry
@ComponentV2
struct LoginPage {
  @Consumer() navBool: boolean = false;
  @Local navPathStack: NavPathStack = new NavPathStack();
  @Local tel: string = "";
  @Local password: string = ""
  @Local authCode:string=""
  @Local captchaToken:string=""
  @Local iconList: string[] = ["", "",""]
  @Local indexModel:IndexModel=PersistenceV2.connect(IndexModel,()=>new IndexModel("","未登录"))!
  @Local mainModel:MainModel=PersistenceV2.connect(MainModel,()=>new MainModel("","",""))!;
  @Builder titleBar(){
    Column(){
      Text("登录页面").fontSize(25).fontWeight(600)
        .lineHeight(40).margin({top:10})
    }.width("80%")
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
  aboutToAppear(): void {
    this.getAuthCode();
  }
  build() {
    NavDestination() {
      Column() {
        Row() {
          Text("用户登录").fontSize(30).fontWeight(700)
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
          Text("密码:").width(70)
          TextInput({ placeholder: "请输入密码", text: this.password })
            .type(InputType.Password)
            .maxLength(26)
            .width(200)
            .onChange((value: string) => {
              this.password = value;
              if (/^\w{6,26}$/.test(value)) {
                // if(/^(?=\D+\d)(?=.*[A-Z])(?=.*[a-z])[A-Za-z0-9_-!@$&*]{6,26}$/.test(value)){
                this.iconList[1] = "app.media.success"
              } else {
                this.iconList[1] = "app.media.error"
              }
            })
          Image($r(this.iconList[1])).width(20).margin({ left: 5 })
        }.margin({ top: 20 })

        Row() {
          Text("验证码:").width(70)
          TextInput({ placeholder: "验证码", text: this.authCode })
            .type(InputType.Normal)
            .maxLength(4)
            .width(120)
            .onChange((value: string) => {
              this.authCode = value;
            })
          Image(this.iconList[2]).width(100).height(30).margin({ left: 5 }).backgroundColor("#ccc")
        }.margin({top:20})

        Row(){
          Button("登录").onClick(()=>{
            api.post("/api/user/login",{loginname:this.tel,password:this.password,authCode:this.authCode,captchaToken:this.captchaToken} as ILoginItem).then((res:AxiosResponse)=>{
              if(res.data.code==="200"){
                this.mainModel.userName=res.data.data.username;
                this.mainModel.token=res.data.data.token;
                this.mainModel.userId=res.data.data.userid;
                this.navBool=false;
                this.navPathStack.pop();
              }
            })
          })
          Button("注册").onClick(()=>{
            this.navPathStack.pushPath({name:"register"});
          })
        }.margin({top:60}).width("80%").justifyContent(FlexAlign.SpaceEvenly)
      }
    }.onReady((context: NavDestinationContext) => {
      this.navPathStack = context.pathStack;
    }).onBackPressed(() => {
      this.navBool = false;
      this.navPathStack.pop()
      return true;
    }).title(this.titleBar())
  }

  public getAuthCode(){
      api.get("/api/user/authcode").then(async (res:AxiosResponse)=>{
        this.iconList[2]="data:image/png;base64,"+res.data.data;
        this.captchaToken=res.data.captchaToken || "";
      })
  }
}
/*
 * 登录 无缝登录 免密登录
 * 第一次登录时输入用户名和密码，服务器收到用户名和密码，会做加密
 * 加密（加密和解密）
 *  有两种，一种是对称加密，一种非对称加密
 * 对称加密  就是把内容使用一个秘钥加密生成结果，然后可以用这个结果使用秘钥在做解密，
 *        秘钥既可以使用作为加密的，也可使用与用于解密
 * 非对称加密 就是把内容使用私有做加密生成结果，然后使用把加密结果使用公钥做解密
 *      加密和解密的密码是两个不同
 * 只加密不能解密 （md5）
 * 使用md5做加密，加密后形成结果不能解密，相同的内容加密的结果是一致，所以通常
 * 我们会加密后把md5加密的结果和用户名都发送给客户端，客户端每次登录时候把
 * md5和用户名发给服务端，服务端根据用户名从数据库中查找到密码，然后重新使用
 * md5和用户名重新md5加密，加密的结果和客户端发来的字符串做比对，如果相同则认为已登录
 * （为了一个阶段性秘钥，一般我们会被用户+密码+本年本月月的第一天这个字符串一起加密）
 *
 * （第一种写法把用户名和密码变成对象{user:"",password:""}这个对象做加密，做对称加密和非对称加密）
 *  （第二种写法就是把用户名+密码+本年本月的第一天字符串加密为md5）
 *
 * 加密的后的字符串结果叫做token，一般都不会让客户端主动发送，这样容易暴露，一般我们
 * 会使用写入cookie，cookie把这个数据存储起来（网页面中使用），我们的手机端没有
 *
 * */
