package host;

import game.MenuModel.Store;

class FileStore {
  public static function create(?nativeDirectory: String): Store {
    #if sys
    var root = nativeDirectory ?? haxe.io.Path.join([lime.system.System.applicationStorageDirectory, "soncin-haxe"]);
    return {
      read: name -> {
        try {
          return sys.io.File.getContent(haxe.io.Path.join([root, name]));
        } catch (_:Dynamic) {
          return null;
        }
      },
      write: (name, data) -> {
        try {
          sys.FileSystem.createDirectory(root);
          sys.io.File.saveContent(haxe.io.Path.join([root, name]), data);
        } catch (error:Dynamic) {
          trace('Could not save player profiles: $error');
        }
      }
    };
    #elseif html5
    return {
      read: name -> {
        try {
          return js.Browser.window.localStorage.getItem("soncin-haxe:" + name);
        } catch (_:Dynamic) {
          return null;
        }
      },
      write: (name, data) -> {
        try {
          js.Browser.window.localStorage.setItem("soncin-haxe:" + name, data);
        } catch (error:Dynamic) {
          trace('Could not save player profiles: $error');
        }
      }
    };
    #end
  }
}
