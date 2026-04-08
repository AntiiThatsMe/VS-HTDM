package states.stages;

class Paper extends BaseStage
{
	var bgPath:String = 'backgrounds/drawme/';

    var bg:FlxSprite;
    var ground:FlxSprite;

	override function create()
	{	
        bg = new FlxSprite(-100, 0).loadGraphic(Paths.image(bgPath + 'PAPERBGNEW', 'shared'));
        bg.scrollFactor.set(0.9, 0.9);
        add(bg);

        ground = new FlxSprite(-100, 695).loadGraphic(Paths.image(bgPath + 'paperfloor', 'shared'));
        add(ground);
	}
}