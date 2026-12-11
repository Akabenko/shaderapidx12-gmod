// Graphics Gems from CryENGINE 3 (Sousa, SIGGRAPH 2013): https://www.slideshare.net/TiagoAlexSousa/graphics-gems-from-cryengine-3-siggraph-2013
// Based on CryTeck CryEngine 3 — Advances in Real-Time Rendering cource
// Implementation by LVutner

#ifndef COMMON_VELOCITY_ENCODING_H
#define COMMON_VELOCITY_ENCODING_H

float2 VelocityEncode(float2 v)
{
    v = sqrt(abs(v)) * select(v.xy > 0.0, 1.0, -1.0);
    v = v * 0.5f + 127.0 / 255.0;
    return v;
}

float2 VelocityDecode(float2 v)
{
    v = (v - 127.0 / 255.0) * 2.0;
    v = (v * v) * select(v.xy > 0.0, 1.0, -1.0);
    return v;
}

#endif
