package states;

import backend.WeekData;
import backend.Highscore;
import backend.Song;

import objects.HealthIcon;
import objects.MusicPlayer;

import substates.GameplayChangersSubstate;
import substates.ResetScoreSubState;

import flixel.math.FlxMath;

class FreeplayState extends MusicBeatState
{
	var songs:Array<SongMetadata> = [];

	var selector:FlxText;
	private static var curSelected:Int = 0;
	var lerpSelected:Float = 0;
	var curDifficulty:Int = -1;
	private static var lastDifficultyName:String = Difficulty.getDefault();

	var scoreText:FlxText;
	var lerpScore:Int = 0;
	var lerpRating:Float = 0;
	var intendedScore:Int = 0;
	var intendedRating:Float = 0;

	private var curPlaying:Bool = false;

	private var iconArray:Array<HealthIcon> = [];

	var intendedColor:Int;
	var colorTween:FlxTween;

	var missingTextBG:FlxSprite;
	var missingText:FlxText;

	var bottomString:String;
	var bottomText:FlxText;
	var bottomBG:FlxSprite;

	var songTxt:FlxText;
	var songBG:FlxSprite;

	var player:MusicPlayer;

	public static var songNum:Int = 0;

	var bg:FlxSprite;
	var arrowL:FlxSprite;
	var arrowR:FlxSprite;
	var charPaper:FlxSprite;
	var bf:FlxSprite;
	var opponent:FlxSprite;

	var percentage:FlxText;
	var htdmDiff:FlxSprite;
	var songName:String;

	override function create()
	{
		//Paths.clearStoredMemory();
		//Paths.clearUnusedMemory();
		
		persistentUpdate = true;
		PlayState.isStoryMode = false;
		WeekData.reloadWeekFiles(false);

		#if DISCORD_ALLOWED
		// Updating Discord Rich Presence
		DiscordClient.changePresence("In the Menus", null);
		#end

		for (i in 0...WeekData.weeksList.length) {
			if(weekIsLocked(WeekData.weeksList[i])) continue;

			var leWeek:WeekData = WeekData.weeksLoaded.get(WeekData.weeksList[i]);
			var leSongs:Array<String> = [];
			var leChars:Array<String> = [];

			for (j in 0...leWeek.songs.length)
			{
				leSongs.push(leWeek.songs[j][0]);
				leChars.push(leWeek.songs[j][1]);
			}

			WeekData.setDirectoryFromWeek(leWeek);
			for (song in leWeek.songs)
			{
				var colors:Array<Int> = song[2];
				if(colors == null || colors.length < 3)
				{
					colors = [146, 113, 253];
				}
				addSong(song[0], i, song[1], FlxColor.fromRGB(colors[0], colors[1], colors[2]));
			}
		}
		Mods.loadTopMod();

		bg = new FlxSprite().loadGraphic(Paths.image('freeplay/cardboard'));
		add(bg);
		bg.screenCenter();


		charPaper = new FlxSprite(384.5, 100).loadGraphic(Paths.image('freeplay/charPaper'));
		charPaper.scale.set(1.3, 1.3);
		add(charPaper);

		opponent = new FlxSprite(200, 251);
		opponent.frames = Paths.getSparrowAtlas('freeplay/freeplayGuys');

		opponent.animation.addByPrefix('bar', 'bar instance 1', 24, true);
		opponent.animation.addByPrefix('coolguy', 'coolguy instance 1', 24, true);
		opponent.animation.addByPrefix('drew', 'drew instance 1', 24, true);
		opponent.animation.addByPrefix('fishy-friend', 'fishy-friend instance 1', 24, true);
		opponent.animation.addByPrefix('gf', 'gf instance 1', 24, true);
		opponent.animation.addByPrefix('htdm', 'htdm instance 1', 24, true);
		opponent.animation.addByPrefix('htdm-complex', 'htdm-complex instance 1', 24, true);
		opponent.animation.addByPrefix('htdm-mad', 'htdm-mad instance 1', 24, true);
		opponent.animation.addByPrefix('htdm-initial', 'htdm-paper instance 1', 24, true);
		opponent.animation.addByPrefix('htdm-old', 'htdm-old instance 1', 24, true);
		opponent.animation.addByPrefix('htdm-stick', 'htdm-stick instance 1', 24, true);
		opponent.animation.addByPrefix('jared', 'jared instance 1', 24, true);
		opponent.animation.addByPrefix('piggy-p', 'piggy-p', 24, true);
		opponent.animation.addByPrefix('stitches', 'stitches', 24, true);
		opponent.animation.addByPrefix('thingi', 'thingi', 24, true);
		opponent.animation.addByPrefix('htdm-rediscover', 'htdm-rediscover instance 1', 24, true);

		add(opponent);

		bf = new FlxSprite(667, 251);
		bf.frames = Paths.getSparrowAtlas('freeplay/freeplayGuys');
		
		bf.animation.addByPrefix('bf-htdm', 'bf-htdm instance 1', 24, true);
		bf.animation.addByPrefix('bf-htdm2', 'bf-htdm instance 1', 24, true); // only used so the animation resets
		bf.animation.addByPrefix('bf-sideline', 'bf-sideline instance 1', 24, true);
		bf.animation.addByPrefix('bf-complex', 'bf-complex instance 1', 24, true);
		bf.animation.addByPrefix('bf-cool', 'bf-cool instance 1', 24, true);
		bf.animation.addByPrefix('bf-cowboy', 'bf-cowboy instance 1', 24, true);
		bf.animation.addByPrefix('bf-love', 'bf-love instance 1', 24, true);
		bf.animation.addByPrefix('bf-normal', 'bf instance 1', 24, true);
		bf.animation.addByPrefix('fishboy', 'fishboy instance 1', 24, true);
		bf.animation.addByPrefix('fishboy2', 'fishboy instance 1', 24, true);
		bf.animation.addByPrefix('pico', 'pico instance 1', 24, true);
		bf.animation.addByPrefix('bf-rediscover', 'bf-rediscover instance 1', 24, true);

		add(bf);

		arrowL = new FlxSprite(7, 183 - 78);
		arrowL.frames = Paths.getSparrowAtlas('freeplay/arrow');
		arrowL.animation.addByIndices('static', 'arrow', [0], "", 24, false);
		arrowL.animation.addByPrefix('active', 'arrow', 24, false);
		arrowL.scale.set(0.7, 0.7);
		add(arrowL);

		arrowR = new FlxSprite(949, 183 - 78);
		arrowR.frames = Paths.getSparrowAtlas('freeplay/arrow');
		arrowR.animation.addByIndices('static', 'arrow', [0], "", 24, false);
		arrowR.animation.addByPrefix('active', 'arrow', 24, false);
		arrowR.scale.set(0.7, 0.7);
		arrowR.flipX = true;
		add(arrowR);

		WeekData.setDirectoryFromWeek();
		scoreText = new FlxText(250, 610, 800, "", 40);
		scoreText.setFormat(Paths.font("qfont.ttf"), 40, FlxColor.WHITE, CENTER);
		scoreText.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 2);

		percentage = new FlxText(250, 640, 800, "", 40);
		percentage.setFormat(Paths.font("qfont.ttf"), 40, FlxColor.WHITE, CENTER);
		percentage.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 2);

		songBG = new FlxSprite(331.5, 438).loadGraphic(Paths.image('freeplay/paper'));
		songBG.scale.set(1, 0.6);

		songTxt = new FlxText(240, 545, 800, songName);
		songTxt.setFormat(Paths.font("qfont.ttf"), 90, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		songTxt.setBorderStyle(FlxTextBorderStyle.OUTLINE, FlxColor.BLACK, 2);

		htdmDiff = new FlxSprite(910, 383);
		htdmDiff.frames = Paths.getSparrowAtlas('freeplay/diff');
		htdmDiff.animation.addByPrefix('easy', 'easy', 24, false);
		htdmDiff.animation.addByPrefix('medium', 'normal', 24, false);
		htdmDiff.animation.addByPrefix('hard', 'hard', 24, false);

		add(songBG);
		add(songTxt);
		add(scoreText);
		add(percentage);
		add(htdmDiff);

		missingTextBG = new FlxSprite().makeGraphic(FlxG.width, FlxG.height, FlxColor.BLACK);
		missingTextBG.alpha = 0.6;
		missingTextBG.visible = false;
		add(missingTextBG);
		
		missingText = new FlxText(50, 0, FlxG.width - 100, '', 24);
		missingText.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		missingText.scrollFactor.set();
		missingText.visible = false;
		add(missingText);

		songTxt.text = songName;
		switchSongs(songNum);

		bottomBG = new FlxSprite(0, FlxG.height - 26).makeGraphic(FlxG.width, 26, 0xFF000000);
		bottomBG.alpha = 0.6;
		add(bottomBG);

		var leText:String = "Press SPACE to listen to the Song / Press CTRL to open the Gameplay Changers Menu / Press RESET to Reset your Score and Accuracy.";
		bottomString = leText;
		var size:Int = 16;
		bottomText = new FlxText(bottomBG.x, bottomBG.y + 4, FlxG.width, leText, size);
		bottomText.setFormat(Paths.font("vcr.ttf"), size, FlxColor.WHITE, CENTER);
		bottomText.scrollFactor.set();
		add(bottomText);
		
		player = new MusicPlayer(this);
		add(player);
		
		changeSelection();
		super.create();
	}

	override function closeSubState() {
		changeSelection(0, false);
		persistentUpdate = true;
		super.closeSubState();
	}

	public function addSong(songName:String, weekNum:Int, songCharacter:String, color:Int)
	{
		songs.push(new SongMetadata(songName, weekNum, songCharacter, color));
	}

	function weekIsLocked(name:String):Bool {
		var leWeek:WeekData = WeekData.weeksLoaded.get(name);
		return (!leWeek.startUnlocked && leWeek.weekBefore.length > 0 && (!StoryMenuState.weekCompleted.exists(leWeek.weekBefore) || !StoryMenuState.weekCompleted.get(leWeek.weekBefore)));
	}

	var instPlaying:Int = -1;
	public static var vocals:FlxSound = null;
	public static var vocals2:FlxSound = null;
	var holdTime:Float = 0;
	override function update(elapsed:Float)
	{
		if (FlxG.sound.music.volume < 0.7)
		{
			FlxG.sound.music.volume += 0.5 * FlxG.elapsed;
		}
		lerpScore = Math.floor(FlxMath.lerp(intendedScore, lerpScore, Math.exp(-elapsed * 24)));
		lerpRating = FlxMath.lerp(intendedRating, lerpRating, Math.exp(-elapsed * 12));

		if (Math.abs(lerpScore - intendedScore) <= 10)
			lerpScore = intendedScore;
		if (Math.abs(lerpRating - intendedRating) <= 0.01)
			lerpRating = intendedRating;

		var ratingSplit:Array<String> = Std.string(CoolUtil.floorDecimal(lerpRating * 100, 2)).split('.');
		if(ratingSplit.length < 2) { //No decimals, add an empty space
			ratingSplit.push('');
		}
		
		while(ratingSplit[1].length < 2) { //Less than 2 decimals in it, add decimals then
			ratingSplit[1] += '0';
		}

		scoreText.text = 'Score: ' + lerpScore;
		percentage.text = ratingSplit.join('.') + '%';

		var shiftMult:Int = 1;
		if(FlxG.keys.pressed.SHIFT) shiftMult = 3;

		if (!player.playingMusic)
		{
			if(songs.length > 1)
			{
				if(FlxG.keys.justPressed.HOME)
				{
					curSelected = 0;
					changeSelection();
					holdTime = 0;	
				}
				else if(FlxG.keys.justPressed.END)
				{
					curSelected = songs.length - 1;
					changeSelection();
					holdTime = 0;	
				}
				if (controls.UI_LEFT_P)
				{
					changeSelection(-shiftMult);
					holdTime = 0;
					arrowL.animation.play("active");

					songNum -= 1;

					//trace(songNum);
					switchSongs(songNum);
				}
				if (controls.UI_RIGHT_P)
				{
					changeSelection(shiftMult);
					holdTime = 0;
					arrowR.animation.play("active");

					songNum += 1;

					switchSongs(songNum);
					//trace(songNum);
				}

				/*if(controls.UI_LEFT || controls.UI_RIGHT)
				{
					var checkLastHold:Int = Math.floor((holdTime - 0.5) * 10);
					holdTime += elapsed;
					var checkNewHold:Int = Math.floor((holdTime - 0.5) * 10);

					if(holdTime > 0.5 && checkNewHold - checkLastHold > 0)
					{
						changeSelection((checkNewHold - checkLastHold) * (controls.UI_LEFT ? -shiftMult : shiftMult));
						switchSongs(songNum);
						songNum += 1;
					}
				}*/

				if(FlxG.mouse.wheel != 0)
				{
					FlxG.sound.play(Paths.sound('scrollMenu'), 0.2);
					changeSelection(-shiftMult * FlxG.mouse.wheel, false);
					switchSongs(songNum);
					songNum += 1;
				}
			}
		}

		if (controls.BACK)
		{
			if (player.playingMusic)
			{
				FlxG.sound.music.stop();
				destroyFreeplayVocals();
				FlxG.sound.music.volume = 0;
				instPlaying = -1;

				player.playingMusic = false;
				player.switchPlayMusic();

				FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);
				FlxTween.tween(FlxG.sound.music, {volume: 1}, 1);
			}
			else 
			{
				persistentUpdate = false;
				if(colorTween != null) {
					colorTween.cancel();
				}
				FlxG.sound.play(Paths.sound('cancelMenu'));
				MusicBeatState.switchState(new MainMenuState());
			}
		}

		if(FlxG.keys.justPressed.CONTROL && !player.playingMusic)
		{
			persistentUpdate = false;
			openSubState(new GameplayChangersSubstate());
		}
		else if(FlxG.keys.justPressed.SPACE)
		{
			if(instPlaying != curSelected && !player.playingMusic)
			{
				destroyFreeplayVocals();
				FlxG.sound.music.volume = 0;

				var songLowercase:String = Paths.formatToSongPath(songs[curSelected].songName);

				Mods.currentModDirectory = songs[curSelected].folder;
				var poop:String = songs[curSelected].songName.toLowerCase();
				PlayState.SONG = Song.loadFromJson(songLowercase, songLowercase);
				if (PlayState.SONG.needsVoices)
				{
					vocals = new FlxSound().loadEmbedded(Paths.voices(PlayState.SONG.song, 'Player'));
					FlxG.sound.list.add(vocals);
					vocals.persist = true;
					vocals.looped = true;

					vocals2 = new FlxSound().loadEmbedded(Paths.voices(PlayState.SONG.song, 'Opponent'));
					FlxG.sound.list.add(vocals2);
					vocals2.persist = true;
					vocals2.looped = true;
				}
				else if (vocals != null && vocals2 != null)
				{
					vocals.stop();
					vocals.destroy();
					vocals = null;

					vocals2.stop();
					vocals2.destroy();
					vocals2 = null;
				}

				FlxG.sound.playMusic(Paths.inst(PlayState.SONG.song), 0.8);
				if(vocals != null && vocals2 != null) //Sync vocals to Inst
				{
					vocals.play();
					vocals.volume = 0.8;

					vocals2.play();
					vocals2.volume = 0.8;
				}
				instPlaying = curSelected;

				player.playingMusic = true;
				player.curTime = 0;
				player.switchPlayMusic();
			}
			else if (instPlaying == curSelected && player.playingMusic)
			{
				player.pauseOrResume(player.paused);
			}
		}
		else if (controls.ACCEPT && !player.playingMusic)
		{
			persistentUpdate = false;
			var songLowercase:String = Paths.formatToSongPath(songs[curSelected].songName);
			var poop:String = songLowercase;
			/*#if MODS_ALLOWED
			if(!FileSystem.exists(Paths.modsJson(songLowercase + '/' + poop)) && !FileSystem.exists(Paths.json(songLowercase + '/' + poop))) {
			#else
			if(!OpenFlAssets.exists(Paths.json(songLowercase + '/' + poop))) {
			#end
				poop = songLowercase;
				curDifficulty = 1;
				trace('Couldnt find file');
			}*/
			trace(poop);

			try
			{
				PlayState.SONG = Song.loadFromJson(poop, songLowercase);
				PlayState.isStoryMode = false;

				trace('CURRENT WEEK: ' + WeekData.getWeekFileName());
				if(colorTween != null) {
					colorTween.cancel();
				}
			}
			catch(e:Dynamic)
			{
				trace('ERROR! $e');

				var errorStr:String = e.toString();
				if(errorStr.startsWith('[file_contents,assets/data/')) errorStr = 'Missing file: ' + errorStr.substring(34, errorStr.length-1); //Missing chart
				missingText.text = 'ERROR WHILE LOADING CHART:\n$errorStr';
				missingText.screenCenter(Y);
				missingText.visible = true;
				missingTextBG.visible = true;
				FlxG.sound.play(Paths.sound('cancelMenu'));

				super.update(elapsed);
				return;
			}
			LoadingState.loadAndSwitchState(new PlayState());

			FlxG.sound.music.volume = 0;
					
			destroyFreeplayVocals();
			#if (MODS_ALLOWED && DISCORD_ALLOWED)
			DiscordClient.loadModRPC();
			#end
		}
		else if(controls.RESET && !player.playingMusic)
		{
			persistentUpdate = false;
			openSubState(new ResetScoreSubState(songs[curSelected].songName, curDifficulty, songs[curSelected].songCharacter));
			FlxG.sound.play(Paths.sound('scrollMenu'));
		}

		songTxt.text = songName;

		super.update(elapsed);
	}

	public static function destroyFreeplayVocals() {
		if(vocals != null && vocals2 != null) {
			vocals.stop();
			vocals.destroy();
			vocals2.stop();
			vocals2.destroy();
		}
		vocals = null;
		vocals2 = null;
	}

	function changeSelection(change:Int = 0, playSound:Bool = true)
	{
		if (player.playingMusic)
			return;

		if(playSound) FlxG.sound.play(Paths.sound('scrollMenu'), 0.4);

		var lastList:Array<String> = Difficulty.list;
		curSelected += change;

		if (curSelected < 0)
			curSelected = songs.length - 1;
		if (curSelected >= songs.length)
			curSelected = 0;
			
		var newColor:Int = songs[curSelected].color;
		if(newColor != intendedColor) {
			if(colorTween != null) {
				colorTween.cancel();
			}
			intendedColor = newColor;
			colorTween = FlxTween.color(bg, 1, bg.color, intendedColor, {
				onComplete: function(twn:FlxTween) {
					colorTween = null;
				}
			});
		}

		intendedScore = Highscore.getScore(songs[curSelected].songName);
		intendedRating = Highscore.getRating(songs[curSelected].songName);

		// selector.y = (70 * curSelected) + 30;
		
		Mods.currentModDirectory = songs[curSelected].folder;
		PlayState.storyWeek = songs[curSelected].week;
	}

	var _drawDistance:Int = 4;
	var _lastVisibles:Array<Int> = [];

	function switchSongs(num:Int)
		{
			switch(num)
			{
				case 15: //copy everyhting from case 0
					songNum = 0; 

					opponent.animation.play("gf");
					dadOffsets(409, 256 - 78);
					bf.animation.play("bf-love");
					bfOffsets(708, 251 - 78);
					songName = "Tutorial";

					difficulty("easy");

				
				case 0: 
					opponent.animation.play("gf");
					dadOffsets(409, 256 - 78);
					bf.animation.play("bf-love");
					bfOffsets(708, 251 - 78);
					songName = "Tutorial";

					difficulty("easy");


				case 1: 
					opponent.animation.play("htdm");
					dadOffsets(442, 277 - 78);
					bf.animation.play("bf-htdm");
					bfOffsets(708, 251 - 78);
					songName = "Drawing";

					difficulty("hard");


				case 2: 
					opponent.animation.play("htdm-mad");
					dadOffsets(442, 277 - 78);
					bf.animation.play("bf-htdm2");
					bfOffsets(708, 251 - 78);
					songName = "Golden Time";

					difficulty("medium");


				case 3: 
					opponent.animation.play("htdm-complex");
					dadOffsets(428, 247 - 78);
					bf.animation.play("bf-complex");
					bfOffsets(708, 229 - 78);
					songName = "Complication";

					difficulty("hard");

				case 4: 
					opponent.animation.play("htdm-stick");
					dadOffsets(424, 261 - 78);
					bf.animation.play("bf-htdm");
					bfOffsets(708, 251 - 78);
					songName = "Paperthin";

					difficulty("medium");


				case 5: 
					opponent.animation.play("bar");
					dadOffsets(405, 295 - 78);
					bf.animation.play("bf-sideline");
					bfOffsets(708, 251 - 78);
					songName = "Sideline";

					difficulty("medium");


				case 6:
					opponent.animation.play("htdm-initial");
					dadOffsets(425, 404 - 78);
					bf.animation.play("bf-normal");
					bfOffsets(708, 251 - 78);
					songName = "Initial";

					difficulty("medium");



				case 7: 
					opponent.animation.play("htdm-rediscover");
					dadOffsets(415, 277 - 78);
					bf.animation.play("bf-rediscover");
					bfOffsets(718, 251 - 78);
					songName = "Rediscovery";

					difficulty("medium");
				
				case 8: 
					dadOffsets(404, 190 - 78);
					opponent.animation.play("stitches");
					bf.animation.play("bf-htdm");
					bfOffsets(708, 251 - 78);
					songName = "Stitching";

					difficulty("hard");

				case 9: 
					opponent.animation.play("drew");
					dadOffsets(411, 246 - 78);
					bf.animation.play("bf-cowboy");
					bfOffsets(708, 251 - 78);
					songName = "Quickdraw";

					difficulty("medium");
				
				case 10: 
					opponent.animation.play("coolguy");
					dadOffsets(434, 268 - 78);
					bf.animation.play("bf-cool");
					bfOffsets(708, 251 - 78);
					songName = "Cya";

					difficulty("easy");

				
				case 11: 
					opponent.animation.play("thingi");
					dadOffsets(423, 244 - 78);
					bf.animation.play("bf-htdm");
					bfOffsets(708, 251 - 78);
					songName = "The Steppers";

					difficulty("hard");

				case 12: 
					opponent.animation.play("jared");
					dadOffsets(421, 219 - 78);
					bf.animation.play("bf-normal");
					bfOffsets(708, 251 - 78);
					songBG.scale.set(1, 0.6);
					songName = "Jared";

					difficulty("medium");

				case 13: 
					opponent.animation.play("fishy-friend");
					dadOffsets(431, 325 - 78);
					bf.animation.play("fishboy");
					bfOffsets(708, 251 - 78);
					songName = "Fishy Glens Battle Boogie";
					songBG.scale.set(1.7, 0.6);

					difficulty("medium");

				case 14: 
					opponent.animation.play("piggy-p");
					dadOffsets(431, 231 - 78);
					bf.animation.play("fishboy2");
					bfOffsets(708, 251 - 78);
					songName = "Boingilyoing";
					songBG.scale.set(1, 0.6);

					difficulty("medium");
				case -1: //copy everyhting from case 14
					songNum = 14; 
					opponent.animation.play("piggy-p");
					dadOffsets(431, 231 - 78);
					bf.animation.play("fishboy");
					bfOffsets(708, 251 - 78);
					songName = "Boingilyoing";

					difficulty("medium");
			}
		}

	function dadOffsets(xOffset:Int, yOffset:Int)
		{
			opponent.x = xOffset;
			opponent.y = yOffset;
		}

	function bfOffsets(xOffset:Int, yOffset:Int)
		{
			bf.x = xOffset;
			bf.y = yOffset;
		}

	function difficulty(diff:String)
		{
			switch (diff)
			{
				case "easy": htdmDiff.animation.play("easy");
				case "medium": htdmDiff.animation.play("medium");
				case "hard": htdmDiff.animation.play("hard");
			}
		}

	override function destroy():Void
	{
		super.destroy();

		FlxG.autoPause = ClientPrefs.data.autoPause;
		if (!FlxG.sound.music.playing)
			FlxG.sound.playMusic(Paths.music('freakyMenu'));
	}	
}

class SongMetadata
{
	public var songName:String = "";
	public var week:Int = 0;
	public var songCharacter:String = "";
	public var color:Int = -7179779;
	public var folder:String = "";
	public var lastDifficulty:String = null;

	public function new(song:String, week:Int, songCharacter:String, color:Int)
	{
		this.songName = song;
		this.week = week;
		this.songCharacter = songCharacter;
		this.color = color;
		this.folder = Mods.currentModDirectory;
		if(this.folder == null) this.folder = '';
	}
}