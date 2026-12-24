package modcharting;

import flixel.math.FlxAngle;
import openfl.geom.Vector3D;
import flixel.math.FlxMath;

typedef Quaternion =
{
    var x:Float;
    var y:Float;
    var z:Float;
    var w:Float;
};

//me whenthe
class SimpleQuaternion
{
    //no more gimbal lock fuck you
    // out (opsional): isi supaya tidak membuat objek baru tiap dipanggil
    public static function fromEuler(roll:Float, pitch:Float, yaw:Float, ?out:Quaternion) : Quaternion
    {
        //https://en.wikipedia.org/wiki/Conversion_between_quaternions_and_Euler_angles
        var r = roll * FlxAngle.TO_RAD;
        var p = pitch * FlxAngle.TO_RAD;
        var y = yaw * FlxAngle.TO_RAD;
        var cr = FlxMath.fastCos(r);
        var sr = FlxMath.fastSin(r);
        var cp = FlxMath.fastCos(p);
        var sp = FlxMath.fastSin(p);
        var cy = FlxMath.fastCos(y);
        var sy = FlxMath.fastSin(y);

        if (out == null) out = {x: 0, y: 0, z: 0, w: 0};
        out.w = cr * cp * cy + sr * sp * sy;
        out.x = sr * cp * cy - cr * sp * sy;
        out.y = cr * sp * cy + sr * cp * sy;
        out.z = cr * cp * sy - sr * sp * cy;
        return out;
    }
    public static function transformVector(v:Vector3D, q:Quaternion) : Vector3D
    {
        return v;
    }
    public static function normalize(q:Quaternion) : Quaternion
    {
        var length = Math.sqrt(q.w*q.w + q.x*q.x + q.y*q.y + q.z*q.z);
        q.w /= length;
        q.x /= length;
        q.y /= length;
        q.z /= length;
        return q;
    }
    public static function conjugate(q:Quaternion) : Quaternion
    {
        q.y = -q.y;
        q.z = -q.z;
        q.w = -q.w;
        return q;
    }
    public static function multiply(q1:Quaternion, q2:Quaternion) : Quaternion
    {
        var x = q1.x * q2.x - q1.y * q2.y - q1.z * q2.z - q1.w * q2.w;
        var y = q1.x * q2.y + q1.y * q2.x + q1.z * q2.w - q1.w * q2.z;
        var z = q1.x * q2.z - q1.y * q2.w + q1.z * q2.x + q1.w * q2.y;
        var w = q1.x * q2.w + q1.y * q2.z - q1.z * q2.y + q1.w * q2.x;

        q1.x = x;
        q1.y = y;
        q1.z = z;
        q1.w = w;
        return q1;
    }
}
