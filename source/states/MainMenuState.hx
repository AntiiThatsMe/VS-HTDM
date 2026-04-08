package states;

import flixel.FlxObject;
import flixel.addons.transition.FlxTransitionableState;
import flixel.effects.FlxFlicker;
import lime.app.Application;
import states.editors.MasterEditorMenu;
import options.OptionsState;

class MainMenuState extends MusicBeatState
{
	public static var psychEngineVersion:String = '0.7.3'; // This is also used for Discord RPC
	public static var curSelected:Int = 0;

	var optionShit:Array<String> = [
		'story_mode',
		'freeplay',
		#if MODS_ALLOWED 'mods', #end
		#if ACHIEVEMENTS_ALLOWED 'awards', #end
		'credits',
		#if !switch 'donate', #end
		'options'
	];

	var magenta:FlxSprite;
	var camFollow:FlxObject;

	var htdm:FlxSprite;
	var htdmFace:FlxSprite;
	var htdmText:FlxSprite;

	var storyButton:FlxSprite;
	var freeplayButton:FlxSprite;
	var creditsButton:FlxSprite;
	var settingsButton:FlxSprite;

	var faceOffsetX:Float = 0;
	var faceOffsetY:Float = 0;
	var maxOffset:Float = 20;

	override function create()
	{
		#if MODS_ALLOWED
		Mods.pushGlobalMods();
		#end
		Mods.loadTopMod();

		#if DISCORD_ALLOWED
		// Updating Discord Rich Presence
		DiscordClient.changePresence("In the Menus", null);
		#end

		transIn = FlxTransitionableState.defaultTransIn;
		transOut = FlxTransitionableState.defaultTransOut;

		persistentUpdate = persistentDraw = true;

		var yScroll:Float = Math.max(0.25 - (0.05 * (optionShit.length - 4)), 0.1);
		var bg:FlxSprite = new FlxSprite(-80).loadGraphic(Paths.image('htdmmenu/bg'));
		bg.screenCenter();
		bg.antialiasing = ClientPrefs.data.antialiasing;
		add(bg);

		storyButton = new FlxSprite(20, 20);
		storyButton.frames = Paths.getSparrowAtlas('htdmmenu/menuButtons');
		storyButton.animation.addByPrefix('idle', 'story button instance 1', 24, true);
		storyButton.animation.addByPrefix('hover', 'story button select instance 1', 24, true);
		storyButton.animation.play('idle');
		add(storyButton);

		freeplayButton = new FlxSprite(900, 20);
		freeplayButton.frames = Paths.getSparrowAtlas('htdmmenu/menuButtons');
		freeplayButton.animation.addByPrefix('idle', 'freeplay button instance 1', 24, true);
		freeplayButton.animation.addByPrefix('hover', 'freeplay button select instance 1', 24, true);
		freeplayButton.animation.play('idle');
		add(freeplayButton);

		creditsButton = new FlxSprite(20, 500);
		creditsButton.frames = Paths.getSparrowAtlas('htdmmenu/menuButtons');
		creditsButton.animation.addByPrefix('idle', 'credits button instance 1', 24, true);
		creditsButton.animation.addByPrefix('hover', 'credits button hover instance 1', 24, true);
		creditsButton.animation.play('idle');
		add(creditsButton);

		settingsButton = new FlxSprite(900, 520);
		settingsButton.frames = Paths.getSparrowAtlas('htdmmenu/menuButtons');
		settingsButton.animation.addByPrefix('idle', 'settings button instance 1', 24, true);
		settingsButton.animation.addByPrefix('hover', 'settings button select instance 1', 24, true);
		settingsButton.animation.play('idle');
		add(settingsButton);

		htdmText = new FlxSprite(500, 30);

		htdmText.frames = Paths.getSparrowAtlas('htdmmenu/htdm-text');
		htdmText.animation.addByPrefix('idle', 'Symbol 23', 24, true);
		htdmText.animation.play('idle');
		htdmText.scale.set(1.2, 1.2);
		htdmText.antialiasing = false;
		add(htdmText);

		htdm = new FlxSprite(16, -230);
		htdm.frames = Paths.getSparrowAtlas('htdmmenu/htdm');
		htdm.animation.addByPrefix('intro', 'htdm-intro', 24, false);
		htdm.animation.addByPrefix('idle', 'htdm-idle', 24, true);
		htdm.animation.play('intro');
		add(htdm);

		htdmFace = new FlxSprite(560, 359);
		htdmFace.frames = Paths.getSparrowAtlas('htdmmenu/htdm-face');
		htdmFace.animation.addByPrefix('idle', 'face', 24, true);
		htdmFace.animation.play('idle');
		htdmFace.visible = false;
		add(htdmFace);

		faceOffsetX = (htdm.width - htdmFace.width) / 2;
		faceOffsetY = (htdm.height - htdmFace.height) / 2;

		var psychVer:FlxText = new FlxText(12, FlxG.height - 44, 0, "Psych Engine v" + psychEngineVersion, 12);
		psychVer.scrollFactor.set();
		psychVer.setFormat("VCR OSD Mono", 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(psychVer);
		var fnfVer:FlxText = new FlxText(12, FlxG.height - 24, 0, "Friday Night Funkin' v" + Application.current.meta.get('version'), 12);
		fnfVer.scrollFactor.set();
		fnfVer.setFormat("VCR OSD Mono", 16, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		add(fnfVer);
		changeItem();

		#if ACHIEVEMENTS_ALLOWED
		// Unlocks "Freaky on a Friday Night" achievement if it's a Friday and between 18:00 PM and 23:59 PM
		var leDate = Date.now();
		if (leDate.getDay() == 5 && leDate.getHours() >= 18)
			Achievements.unlock('friday_night_play');

		#if MODS_ALLOWED
		Achievements.reloadList();
		#end
		#end

		super.create();

		FlxG.camera.follow(camFollow, null, 9);
	}

	var selectedSomethin:Bool = false;
	var sel:Int;
	var isHovering:Bool = false;
	var playedSound = false;
	var selectd:Bool = false;

	override function update(elapsed:Float)
	{
		isHovering = false;

		if (FlxG.sound.music.volume < 0.8)
		{
			FlxG.sound.music.volume += 0.5 * elapsed;
			if (FreeplayState.vocals != null)
				FreeplayState.vocals.volume += 0.5 * elapsed;
		}

		var hasPlayedSound:Bool = false;


		if (htdm.animation.curAnim.name == 'intro' && htdm.animation.curAnim.finished)
		{
			htdm.animation.play('idle');
			htdmFace.visible = true;
			htdm.x = 480;
			htdm.y = 187;
		}
		FlxG.mouse.visible = true;

		var faceCenterX = htdm.x + faceOffsetX + htdmFace.width / 2;
		var faceCenterY = htdm.y + faceOffsetY + htdmFace.height / 2;

		var dx = FlxG.mouse.x - faceCenterX;
		var dy = FlxG.mouse.y - faceCenterY;
		var dist = Math.sqrt(dx * dx + dy * dy);

		if (dist > maxOffset)
		{
			dx = (dx / dist) * maxOffset;
			dy = (dy / dist) * maxOffset;
		}

		htdmFace.x = htdm.x + faceOffsetX + dx;
		htdmFace.y = (htdm.y + faceOffsetY + dy) - 85;

		if (FlxG.mouse.overlaps(storyButton)) sel = 0;
		else if (FlxG.mouse.overlaps(freeplayButton)) sel = 1;
		else if (FlxG.mouse.overlaps(creditsButton)) sel = 2;
		else if (FlxG.mouse.overlaps(settingsButton)) sel = 3;		

		for (i in [storyButton, freeplayButton, creditsButton, settingsButton]){
			if(FlxG.mouse.overlaps(i) && !selectd)
			{
				isHovering = true;

				i.animation.play('hover');
				i.offset.set(20, 20);

				if (!playedSound){
					FlxG.sound.play(Paths.sound('scrollMenu'));
					playedSound = true;
				}

				if (FlxG.mouse.justPressed){
					FlxG.sound.play(Paths.sound('confirmMenu'), 0.5);
					storyButton.animation.play('select');
					selectd = true;
					FlxFlicker.flicker(i, 1, 0.06, false, false, function(flick:FlxFlicker)
						{
							switch(sel)
							{
								case 0: MusicBeatState.switchState(new StoryMenuState());
								case 1: MusicBeatState.switchState(new FreeplayState());
								case 2: MusicBeatState.switchState(new CreditsState());
								case 3: MusicBeatState.switchState(new OptionsState());
							}
						});
				}
			}
			else {
				i.animation.play('idle');
				i.offset.set(0, 0); 
			}
		}

		if (!isHovering) playedSound = false;

		super.update(elapsed);
	}

	function changeItem(huh:Int = 0)
	{
		FlxG.sound.play(Paths.sound('scrollMenu'));

		curSelected += huh;
	}
}
