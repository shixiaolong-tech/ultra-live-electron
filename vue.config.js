const { defineConfig } = require('@vue/cli-service');
const path = require('path');
const os = require('os');
console.log('process.env.NODE_ENV:', process.env.NODE_ENV);
console.log('process.env.VUE_APP_RUNTIME_SCENE:', process.env.VUE_APP_RUNTIME_SCENE);

const isProduction = process.env.NODE_ENV === 'production';
const platform = os.platform();

module.exports = defineConfig({
  transpileDependencies: true,
  publicPath: './',
  // Dev-only: serve resource-package icons so the http://localhost page can
  // load them (file:// would be blocked). Keep vue-cli's default static (public)
  // intact, so builtin ./assets/... icons keep working.
  devServer: {
    setupMiddlewares(middlewares, devServer) {
      devServer.app.use('/xmagic-icons', require('express').static(
        path.resolve(__dirname, './tencent-effect-xmagic',
          process.platform === 'darwin' ? 'resources-mac' : 'resources-win',
          'beauty_panel', 'panel_icon')
      ));
      return middlewares;
    },
  },
  configureWebpack: {
    devtool: isProduction ? 'source-map' : 'inline-source-map',
    target: 'electron-renderer',
    resolve: {
      alias: {
        // 强制所有包使用根目录唯一的 vue 实例
        vue: path.resolve(__dirname, './node_modules/vue'),
        'trtc-electron-sdk': path.resolve(__dirname, './node_modules/trtc-electron-sdk'),
      },
    },
    module: {
      rules: [
        {
          test: /\.node$/,
          loader: 'native-ext-loader',
          options: {
            rewritePath: isProduction
              ? platform === 'win32'
                ? './resources'
                : '../Resources'
              : './node_modules/trtc-electron-sdk/build/Release',
          },
        },
      ],
    },
  }
})
