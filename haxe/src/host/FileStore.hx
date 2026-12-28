package host;

import game.MenuModel.Store;

class FileStore {
  // Override the save directory on native or the localStorage namespace on HTML5.
  public static function create(?location: String): Store {
    #if sys
    var root = location ?? haxe.io.Path.join([lime.system.System.applicationStorageDirectory, "soncin-haxe"]);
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
    var prefix = (location ?? "soncin-haxe") + ":";
    return {
      read: name -> {
        try {
          return js.Browser.window.localStorage.getItem(prefix + name);
        } catch (_:Dynamic) {
          return null;
        }
      },
      write: (name, data) -> {
        try {
          js.Browser.window.localStorage.setItem(prefix + name, data);
        } catch (error:Dynamic) {
          trace('Could not save player profiles: $error');
        }
      }
    };
    #end
  }
}
