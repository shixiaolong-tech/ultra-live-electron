/*** light-js-config
***/

// 加载 AEJSBridge.js
light.execute("light://js/AEJSBridge.js");

// 屏幕分辨率信息
let global_screen_width = 720;
let global_screen_height = 1280;
let global_screen_scale = 0.5625;
let global_local = false;

(function () {
    //定义素材对象
    var global = global || (function () {
        return this;
    }());
    var template = {};
    global.template = template;

    let resourcePool = {
        0: new Resource("default_avatar_0.png"),
        1: new Resource("default_avatar_1.jpg"),
        2: new Resource("default_avatar_2.jpg"),
        3: new Resource("default_avatar_3.jpg"),
        4: new Resource("default_avatar_4.jpg"),
        5: new Resource("default_avatar_wenhao.png")
    };
    global.resourcePool=resourcePool;

    template.startRecord = false;
    template.cameraCapture = false;
    template.userInfoList = [];

    template.frameCnt = 0;
    template.startTime = -1;
    template.infoReady = false;
    template.endLoop = false;

    template.downloadReqInfoList = [];
    template.downloadRspInfoList = [];

    template.trueFriendCount = 0;

    template.sendDataToSDK = function (key, params = {}) {
        let result = new light.MapStringString();
        result.set(key, JSON.stringify(params));
        template.eventManager.emit(new light.LightAssetStatusEvent(template.entityManager, "lightAsset.process.result", result)); // 向业务层传递数据
        console.error("jiaxuandebug sendDataToSDK: key: " + key + ", params: " + JSON.stringify(params));
    }

    template.onInputEvent = function (params) {
        console.error("jiaxuandebug onInputEvent params:", JSON.stringify(params));

        const startRecordParams = params["event.script.lightsdk.CameraStartRecord"]; // 业务层传递开始录制数据
        if (startRecordParams) {
            console.error("jiaxuandebug startRecordParams:", JSON.stringify(startRecordParams));
            template.startRecord = true;
        }

        const cameraCaptureParams = params["event.script.lightsdk.CameraCapture"]; // 业务层传递开始拍摄数据
        if (cameraCaptureParams) {
            console.error("jiaxuandebug cameraCaptureParams:", JSON.stringify(cameraCaptureParams));
            template.cameraCapture = true;
        }

        const scriptParams = params["event.script.params"];
        if (scriptParams == undefined) {
            console.error("jiaxuandebug scriptParams is empty");
            return;
        }

        const userInfoParams = scriptParams["lightasset.behaviour.lightCameraPBRes"]; // 业务层传递用户信息数据
        if (userInfoParams) {
            console.error("jiaxuandebug userInfoParams:", JSON.stringify(userInfoParams));
            if (userInfoParams["type"] == "get_user_top_relation") {
                try {
                    let origList = JSON.parse(userInfoParams["data"]);
                    template.userInfoList = origList.slice(0, Math.min(10, origList.length));
                    template.trueFriendCount = template.userInfoList.length;
                } catch {
                    template.userInfoList = [];
                    template.trueFriendCount = 0;
                }

                // 批量下载用户头像
                for (let i = 0; i < template.userInfoList.length; i++) {
                    template.downloadReqInfoList.push({ "Uuid": i.toString(), "URL": template.userInfoList[i].AvatarUrl });
                }

                // 返回好友数小于3人时需补齐到3人
                if (template.userInfoList.length < 3) {
                    for (let i = template.userInfoList.length; i < 3; i++) {
                        template.userInfoList.push(template.defaultUserInfoList[i]);
                    }
                }
                
                if (template.trueFriendCount != 0) {
                    template.sendDataToSDK("lightasset.behaviour.lightCameraResListDownloadReq", { "resourceList": JSON.stringify(template.downloadReqInfoList) });
                } else {
                    template.infoReady = true;
                    template.xuanzequPag.enabled = true;
                }
            }
        }

        const resDownRspParams = scriptParams["lightCameraResListDownloadRsp"]; // 业务层传递资源下载数据（用户头像）
        if (resDownRspParams) {
            console.error("jiaxuandebug resDownRspParams:", JSON.stringify(resDownRspParams));
            template.downloadRspInfoList = JSON.parse(JSON.stringify(resDownRspParams));

            for (let i = 0; i < template.downloadRspInfoList.length; i++) {
                const { Uuid, LocalFilePath } = template.downloadRspInfoList[i];

                // 头像下载失败则使用本地默认头像
                if (LocalFilePath == "") {
                    template.userInfoList[parseInt(Uuid)].AvatarUrl = global.resourcePool[0].key;
                } else {
                    template.userInfoList[parseInt(Uuid)].AvatarUrl = LocalFilePath;
                }
            }

            template.infoReady = true;
            template.xuanzequPag.enabled = true;
        }
    }

    function getProperNickname(nickname) {
        const charList = Array.from(nickname);
        let len = 0;
        let res = "";
        for (let i = 0; i < charList.length; i++) {
            len += charList[i].charCodeAt(0) < 256 ? 1 : 2;
            if (len > 18) {
                res += "…"
                break;
            }
            res += charList[i];
        }
        return res;
    }

    template.onTemplateInit = function (entityManager, eventManager) {
        console.error("jiaxuandebug onTemplateInit");
        template.eventManager = eventManager;
        template.entityManager = entityManager;

        template.xuanzequPag = light.getComponent(entityManager.getEntityByName("xuanzequ"), "PAGAsset");
        template.xuanzequPag.replacement.get(0).src = "";
        template.xuanzequPag.enabled = false;

        template.sendDataToSDK("lightasset.behaviour.lightCameraPBReq", { "requestName": "get_user_top_relation" });
        template.sendDataToSDK("lightasset.behaviour.friendSelected", { "selectedList": JSON.stringify([]) });

        template.defaultUserInfoList = [
            {
                "NickName": "王小明",
                "Uin": "11111",
                "AvatarUrl": global.resourcePool[1].key
            },
            {
                "NickName": "李小刚",
                "Uin": "22222",
                "AvatarUrl": global.resourcePool[2].key
            },
            {
                "NickName": "张小丽",
                "Uin": "33333",
                "AvatarUrl": global.resourcePool[3].key
            },
            {
                "NickName": "牛小伟",
                "Uin": "44444",
                "AvatarUrl": global.resourcePool[4].key
            }
        ];

        // 测试用
        if (global_local) {
            // template.userInfoList = template.defaultUserInfoList;
            // template.trueFriendCount = template.userInfoList.length;
            // template.infoReady = true;
            // template.xuanzequPag.enabled = true;

            template.onInputEvent({ "event.script.params": { "lightasset.behaviour.lightCameraPBRes": { "type": "get_user_top_relation", "data": "" } } });
        }
        template.startRecord = true;

    }

    template.onFrameUpdate = function (currentTime, entityManager, eventManager) {
        template.frameCnt += 1;
        if (template.cameraCapture && !template.endLoop) {
            template.xuanzequPag.replacement.get(0).src = "？？？";
            template.xuanzequPag.replacement.get(1).src = global.resourcePool[5].key;
            return;
        }

        if (template.startRecord) {
            if (!template.infoReady) {
                return;
            }
            template.startTime = currentTime;
            template.startRecord = false;
            template.endLoop = false;
        }

        if (template.endLoop) {
            return;
        }

        if (template.startTime != -1 && currentTime - template.startTime >= 3000) {
            template.endLoop = true;
            template.startTime = -1;

            template.randomResult = Math.floor(Math.random()*template.trueFriendCount);
            const nickName = template.userInfoList[template.randomResult].NickName;
            template.xuanzequPag.replacement.get(0).src = [...nickName].length > 9 ? getProperNickname(nickName) : nickName;
            template.xuanzequPag.replacement.get(1).src = template.userInfoList[template.randomResult].AvatarUrl;

            const selectedList = [];
            if (template.trueFriendCount != 0) {
                selectedList.push({ "uin": template.userInfoList[template.randomResult].Uin, "nickname": template.userInfoList[template.randomResult].NickName });
            }
            template.sendDataToSDK("lightasset.behaviour.friendSelected", { "selectedList": JSON.stringify(selectedList) });

            return;
        }

        const nickName = template.userInfoList[Math.floor(template.frameCnt / 3) % template.userInfoList.length].NickName;
        template.xuanzequPag.replacement.get(0).src = [...nickName].length > 9 ? getProperNickname(nickName) : nickName;
        template.xuanzequPag.replacement.get(1).src = template.userInfoList[Math.floor(template.frameCnt / 3) % template.userInfoList.length].AvatarUrl;
    }

}());
