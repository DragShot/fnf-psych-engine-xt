package;

import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxSubState;
import flixel.FlxSprite;
import flixel.math.FlxMath;
import flixel.math.FlxPoint;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.tweens.FlxEase;
import flixel.tweens.FlxTween;
import flixel.text.FlxText;
import flixel.group.FlxGroup;

class GameOverSubstate extends MusicBeatSubstate
{
	public var boyfriend:Boyfriend;
	var camFollow:FlxPoint;
	var camFollowPos:FlxObject;
	var updateCamera:Bool = false;
	var playingDeathSound:Bool = false;

	var stageSuffix:String = "";

	public static var characterName:String = 'bf-dead';
	public static var deathSoundName:String = 'fnf_loss_sfx';
	public static var loopSoundName:String = 'gameOver';
	public static var endSoundName:String = 'gameOverEnd';

	public static var instance:GameOverSubstate;

	// XT: Enhanced death screen
	var statsGroup:FlxGroup;
	var statsBG:FlxSprite;
	var deathCountText:FlxText;
	var scoreText:FlxText;
	var accuracyText:FlxText;
	var missesText:FlxText;
	var deathCauseText:FlxText;
	var hintsText:FlxText;

	public static function resetVariables() {
		characterName = 'bf-dead';
		deathSoundName = 'fnf_loss_sfx';
		loopSoundName = 'gameOver';
		endSoundName = 'gameOverEnd';
	}

	override function create()
	{
		instance = this;
		PlayState.instance.callOnLuas('onGameOverStart', []);

		super.create();
	}

	public function new(x:Float, y:Float, camX:Float, camY:Float)
	{
		super();

		PlayState.instance.setOnLuas('inGameOver', true);

		Conductor.songPosition = 0;

		boyfriend = new Boyfriend(x, y, characterName);
		boyfriend.x += boyfriend.positionArray[0];
		boyfriend.y += boyfriend.positionArray[1];
		add(boyfriend);

		camFollow = new FlxPoint(boyfriend.getGraphicMidpoint().x, boyfriend.getGraphicMidpoint().y);

		FlxG.sound.play(Paths.sound(deathSoundName));
		Conductor.changeBPM(100);
		// FlxG.camera.followLerp = 1;
		// FlxG.camera.focusOn(FlxPoint.get(FlxG.width / 2, FlxG.height / 2));
		FlxG.camera.scroll.set();
		FlxG.camera.target = null;

		boyfriend.playAnim('firstDeath');

		camFollowPos = new FlxObject(0, 0, 1, 1);
		camFollowPos.setPosition(FlxG.camera.scroll.x + (FlxG.camera.width / 2), FlxG.camera.scroll.y + (FlxG.camera.height / 2));
		add(camFollowPos);

		// XT: Enhanced death screen - Create stats display
		createStatsDisplay();
	}

	function createStatsDisplay():Void
	{
		statsGroup = new FlxGroup();
		add(statsGroup);

		// Semi-transparent background
		statsBG = new FlxSprite(20, 20).makeGraphic(400, 280, FlxColor.BLACK);
		statsBG.alpha = 0.7;
		statsBG.scrollFactor.set();
		statsGroup.add(statsBG);

		// Title
		var titleText:FlxText = new FlxText(30, 30, 380, "GAME OVER", 32);
		titleText.setFormat(Paths.font("vcr.ttf"), 32, FlxColor.RED, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		titleText.scrollFactor.set();
		titleText.borderSize = 2;
		statsGroup.add(titleText);

		// Death counter
		var blueBalls:Int = PlayState.deathCounter;
		deathCountText = new FlxText(30, 75, 380, "Blue Balls: " + blueBalls, 24);
		deathCountText.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		deathCountText.scrollFactor.set();
		deathCountText.borderSize = 1.5;
		statsGroup.add(deathCountText);

		// Score
		scoreText = new FlxText(30, 105, 380, "Score: " + PlayState.instance.songScore, 24);
		scoreText.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		scoreText.scrollFactor.set();
		scoreText.borderSize = 1.5;
		statsGroup.add(scoreText);

		// Accuracy
		var accuracy:Float = PlayState.instance.ratingPercent * 100;
		accuracyText = new FlxText(30, 135, 380, "Accuracy: " + FlxMath.roundDecimal(accuracy, 2) + "%", 24);
		accuracyText.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		accuracyText.scrollFactor.set();
		accuracyText.borderSize = 1.5;
		statsGroup.add(accuracyText);

		// Misses
		missesText = new FlxText(30, 165, 380, "Misses: " + PlayState.instance.songMisses, 24);
		missesText.setFormat(Paths.font("vcr.ttf"), 24, FlxColor.WHITE, LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		missesText.scrollFactor.set();
		missesText.borderSize = 1.5;
		statsGroup.add(missesText);

		// Death cause (if available)
		var deathCause:String = PlayState.instance.health <= 0 ? "Ran out of health" : "Unknown";
		deathCauseText = new FlxText(30, 195, 380, "Cause: " + deathCause, 20);
		deathCauseText.setFormat(Paths.font("vcr.ttf"), 20, FlxColor.fromRGB(200, 200, 200), LEFT, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		deathCauseText.scrollFactor.set();
		deathCauseText.borderSize = 1.5;
		statsGroup.add(deathCauseText);

		// Hints at the bottom
		hintsText = new FlxText(30, 230, 380, "ENTER - Retry\nR - Quick Retry\nESC - Exit", 18);
		hintsText.setFormat(Paths.font("vcr.ttf"), 18, FlxColor.YELLOW, CENTER, FlxTextBorderStyle.OUTLINE, FlxColor.BLACK);
		hintsText.scrollFactor.set();
		hintsText.borderSize = 1.5;
		statsGroup.add(hintsText);

		// Fade in animation
		statsBG.alpha = 0;
		FlxTween.tween(statsBG, {alpha: 0.7}, 0.5, {ease: FlxEase.quartOut, startDelay: 0.5});

		for (member in statsGroup.members)
		{
			if (Std.isOfType(member, FlxText))
			{
				var textMember:FlxText = cast member;
				textMember.alpha = 0;
				FlxTween.tween(textMember, {alpha: 1}, 0.5, {ease: FlxEase.quartOut, startDelay: 0.7});
			}
		}
	}

	var isFollowingAlready:Bool = false;
	override function update(elapsed:Float)
	{
		super.update(elapsed);

		PlayState.instance.callOnLuas('onUpdate', [elapsed]);
		if(updateCamera) {
			var lerpVal:Float = CoolUtil.boundTo(elapsed * 0.6, 0, 1);
			camFollowPos.setPosition(FlxMath.lerp(camFollowPos.x, camFollow.x, lerpVal), FlxMath.lerp(camFollowPos.y, camFollow.y, lerpVal));
		}

		if (controls.ACCEPT)
		{
			endBullshit();
		}

		// XT: Quick retry with R key
		if (FlxG.keys.justPressed.R && !isEnding)
		{
			endBullshit();
		}

		if (controls.BACK)
		{
			FlxG.sound.music.stop();
			PlayState.deathCounter = 0;
			PlayState.seenCutscene = false;
			PlayState.chartingMode = false;

			WeekData.loadTheFirstEnabledMod();
			if (PlayState.isStoryMode)
				MusicBeatState.switchState(MusicBeatState.STORYMODE_STATE); //XT: Scripted states
			else
				MusicBeatState.switchState(MusicBeatState.FREEPLAY_STATE); //XT: Scripted states

			FlxG.sound.playMusic(Paths.music('freakyMenu'));
			PlayState.instance.callOnLuas('onGameOverConfirm', [false]);
		}

		if (boyfriend.animation.curAnim != null && boyfriend.animation.curAnim.name == 'firstDeath')
		{
			if(boyfriend.animation.curAnim.curFrame >= 12 && !isFollowingAlready)
			{
				FlxG.camera.follow(camFollowPos, LOCKON, 1);
				updateCamera = true;
				isFollowingAlready = true;
			}

			if (boyfriend.animation.curAnim.finished && !playingDeathSound)
			{
				if (PlayState.SONG.stage == 'tank')
				{
					playingDeathSound = true;
					coolStartDeath(0.2);
					
					var exclude:Array<Int> = [];
					//if(!ClientPrefs.cursing) exclude = [1, 3, 8, 13, 17, 21];

					FlxG.sound.play(Paths.sound('jeffGameover/jeffGameover-' + FlxG.random.int(1, 25, exclude)), 1, false, null, true, function() {
						if(!isEnding)
						{
							FlxG.sound.music.fadeIn(0.2, 1, 4);
						}
					});
				}
				else
				{
					coolStartDeath();
				}
				boyfriend.startedDeath = true;
			}
		}

		if (FlxG.sound.music.playing)
		{
			Conductor.songPosition = FlxG.sound.music.time;
		}
		PlayState.instance.callOnLuas('onUpdatePost', [elapsed]);
	}

	override function beatHit()
	{
		super.beatHit();

		//FlxG.log.add('beat');
	}

	var isEnding:Bool = false;

	function coolStartDeath(?volume:Float = 1):Void
	{
		FlxG.sound.playMusic(Paths.music(loopSoundName), volume);
	}

	function endBullshit():Void
	{
		if (!isEnding)
		{
			isEnding = true;
			boyfriend.playAnim('deathConfirm', true);
			FlxG.sound.music.stop();
			FlxG.sound.play(Paths.music(endSoundName));
			new FlxTimer().start(0.7, function(tmr:FlxTimer)
			{
				FlxG.camera.fade(FlxColor.BLACK, 2, false, function()
				{
					MusicBeatState.resetState();
				});
			});
			PlayState.instance.callOnLuas('onGameOverConfirm', [true]);
		}
	}
}
