/*** light-js-config
//@requireAbility
***/
/* 该脚本流程面板生成 */
// 开始 Flow 生成代码
let parentId = [];
function bindLightAssetFragmentRootEntityId(entityId){
   if(typeof light.parentId === 'undefined'){
      light.parentId = [];
   }
   parentId.push(entityId);
}
light.on('start',function (entityManager, eventManager, scriptSystem) {
   let localParentId = parentId.shift();
   let getRuntimeID = function(id){
      if(typeof localParentId === 'undefined'){
         return id;
      }else{
         return light.EntityUtils.GetRuntimeEntityByID(entityManager, localParentId, id).id;
      }
   }
   var context = new light.NodeContext(entityManager, eventManager, scriptSystem);
   // 实例化
   let pro_Start_1 = context.create("pro/Start");
   pro_Start_1.id = "1";
   let pro_AnimationControl_2 = context.create("pro/AnimationControl");
   pro_AnimationControl_2.id = "2";
   // 属性赋值
   pro_AnimationControl_2.entityId = getRuntimeID(362);
   pro_AnimationControl_2.clipIndex = 0;
   pro_AnimationControl_2.loopCount = 999;
   pro_AnimationControl_2.isPlayTogether = false;
   pro_AnimationControl_2.progress = 0;
   // 数据连接
   // 事件连接
   context.connectEvent(pro_Start_1, "Next", pro_AnimationControl_2, "Play")
   // 编组连接
   // 初始化
   // 数据处理 Node 初始化
   pro_Start_1.Run();
});