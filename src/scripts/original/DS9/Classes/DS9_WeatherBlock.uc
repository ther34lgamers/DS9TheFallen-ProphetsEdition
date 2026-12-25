/*********************************************************************************
*  Copyright 1999 The Collective, Inc.
*
*  Class         DS9_WeatherBlock
*
*  Author        Michel de Messieres
*
*  Date          99-12-01
*
*  Portability   Platform dependent (unreal)
*
*  Description   Management class for rain, snow, hail, typhoons ...
*
*********************************************************************************/

class DS9_WeatherBlock expands Effects;

#exec TEXTURE IMPORT NAME=DS9_WeatherBlock_Icon FILE=Textures\EI_WeatherBlock.pcx GROUP=Skins Mips=Off Mask=Off Flags=2

var(DS9_WeatherBlock) bool bBox;

var(DS9_WeatherBlock) float Breadth;
var(DS9_WeatherBlock) float Width;
var(DS9_WeatherBlock) float Height;
var(DS9_WeatherBlock) float WeatherSpawnRange;	// set this to dictate range of weather spawn

