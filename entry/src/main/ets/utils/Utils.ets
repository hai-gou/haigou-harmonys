export default class Utils{
  private constructor() {
  }
  public static randomColor():string
  {
    return "#"+Math.random().toString(16).slice(2,8)
  }
}