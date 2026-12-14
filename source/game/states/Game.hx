package game.states;

import flixel.util.FlxColor;

import game.objects.*;
import game.objects.built.Office;

class Game extends FlxState
{
  var office:Office;
  var jumpscare:Jumpscare;

  var camButton:Button;

  var curCam(default, set):Int = 0;
  var map:Sprite;
  var mapButtons:Array<Button>;
  var restaurant:Sprite;
  var camMario:Sprite;
  var camSonic:Sprite;
  var camYoshi:Sprite;

  var tailsStage:Int = 0;
  var goldenSonicStage:Int = 0;

  var sonicCurrentCamera(default, set):Int = 0;

  var camJUMP:FlxCamera;
  var camCCTV:FlxCamera;
  var camUI:FlxCamera;

  override function create():Void
  {
    super.create();
    persistentUpdate = persistentDraw = true;

    camJUMP = new FlxCamera();
    camJUMP.bgColor.alpha = 0;
    FlxG.cameras.add(camJUMP, false);

    camCCTV = new FlxCamera();
    camCCTV.bgColor.alpha = 0;
    camCCTV.visible = false;
    FlxG.cameras.add(camCCTV, false);

    camUI = new FlxCamera();
    camUI.bgColor.alpha = 0;
    FlxG.cameras.add(camUI, false);

    office = new Office();
    add(office);

    jumpscare = new Jumpscare();
    jumpscare.camera = camJUMP;
    add(jumpscare);

    camButton = new Button(0, 0, AssetManager.getImage('Buttons/camera_flip_button'));
    camButton.camera = camUI;
    camButton.setHitboxSize(camButton.width, camButton.height);
    camButton.x = FlxG.width * 0.5 - camButton.width * 0.5;
    camButton.y = FlxG.height - camButton.height - 20;
    add(camButton);
    camButton.onHitboxHit = ()->{
      var wasvis:Bool = camCCTV.visible;

      FlxG.camera.visible = wasvis;
      office.buttonDoreL.interactable = wasvis;
      office.buttonLightL.interactable = wasvis;
      office.buttonDoreR.interactable = wasvis;
      office.buttonLightR.interactable = wasvis;

      camCCTV.visible = !wasvis;

      for (butt in mapButtons) butt.interactable = !wasvis;
    }

    restaurant = new Sprite();
    restaurant.camera = camCCTV;
    restaurant.frames = AssetManager.getSparrow('Camera/areas');
    for (i in 1...12) restaurant.animation.addByPrefix('${i-1}', 'Camera${i}_', 24, false);
    restaurant.play('0', false, false, 0, false);
    add(restaurant);

    camSonic = new Sprite();
    camSonic.camera = camCCTV;
    camSonic.frames = AssetManager.getSparrow('Camera/sonic');
    camSonic.animation.addByPrefix('0', 'Camera1_', 24, false);
    camSonic.animation.addByPrefix('1', 'Camera2_', 24, false);
    camSonic.animation.addByPrefix('2', 'Camera3_', 24, false);
    camSonic.animation.addByPrefix('3', 'Camera4_', 24, false);
    camSonic.animation.addByPrefix('5', 'Camera6_', 24, false);
    camSonic.animation.addByPrefix('8', 'Camera9_', 24, false);
    camSonic.animation.addByPrefix('10', 'Camera11_', 24, false);
    camSonic.play('0', false, false, 0, false);
    add(camSonic);

    map = new Sprite(0, 0, AssetManager.getImage('Camera/map'));
    map.camera = camCCTV;
    map.x = FlxG.width - map.width - 19;
    map.y = FlxG.height - map.height - 57;
    add(map);

    mapButtons = [];
    for (i in 0...11)
    {
      //i'm sorry
      var position:Array<Float> = switch (i)
      {
        case 0: [347, 277];
        case 1: [353, 307];
        case 2: [323, 333];
        case 3: [435, 309];
        case 4: [289, 305];
        case 5: [440, 372];
        case 6: [307, 380];
        case 7: [345, 381];
        case 8: [381, 381];
        case 9: [336, 411];
        case 10: [389, 411];
        default: [0, 0];
      }

      var butt:Button = new Button(position[0], position[1]);
      butt.camera = camCCTV;
      butt.frames = AssetManager.getSparrow('Buttons/camera_buttons');
      butt.animation.addByIndices('', 'cam', [i], '', 24, false);
      butt.play('');
      butt.setHitboxSize(butt.width, butt.height);
      butt.onHitboxHit = ()->if(curCam!=i)curCam=i;
      butt.clickToTrigger = true;
      add(butt);
      mapButtons.push(butt);
    }

    curCam = 0;
  }

  var _test:Int = 0;
  override function update(elapsed:Float):Void
  {
    super.update(elapsed);

    if (++_test > 120 && (_test = 0) == 0)
    {
      ++sonicCurrentCamera;
    }
  }

  function set_curCam(index:Int):Int
  {
    mapButtons[curCam].color = FlxColor.WHITE;
    mapButtons[index].color = FlxColor.LIME;

    var frame:Int = 0;
    if (index == 2) // This is Tails' camera.
      frame = tailsStage;
    else if (index == 9) // This is the West Hall Corner camera.
      frame = goldenSonicStage;

    restaurant.play('$index', false, false, frame, false);
    camSonic.visible = index == sonicCurrentCamera && camSonic.animation.exists('$index');

    return curCam = index;
  }

  function set_sonicCurrentCamera(cam:Int):Int
  {
    camSonic.play('$cam', false, false, 0, false);
    camSonic.visible = cam == curCam && camSonic.animation.exists('$cam');

    return sonicCurrentCamera = cam;
  }
}