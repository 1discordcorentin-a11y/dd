-- oink.industries
-- lua source: lua/zarev/vp/za0444/ew0444_stone__wind_naka_copy1_copy1.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r1 + D[2][4])
			r8 = (r3 + 0)
			r9 = (r4 * 2.0)
			r10 = floor(r9)
			r9 = (r1 < 0.0010000000474974513)
			r11 = (r10 < 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r5 * 2.0)
			r13 = fma(r8, 0.83333355064193892, 1)
			r14 = (r10 > 0.0)
			r10 = (r14 and 1.0 or 0.0)
			r14 = floor(r11)
			r11 = fma(r8, 2.0000001241763461, 1)
			r8 = (r3 + (-0.11999999731779099))
			r15 = (0.0 - r12)
			r12 = (r15 + r10)
			r10 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r17 = (r2 * 2.0)
			r18 = (r3 + (-0.2800000011920929))
			r19 = floor(r17)
			r17 = (r14 < 0.0)
			r20 = (r17 and 1.0 or 0.0)
			r17 = (r14 > 0.0)
			r14 = (r17 and 1.0 or 0.0)
			r17 = fma(0.31249969440978759, r8, 1.1000000238418579)
			r21 = fma(0.81249995052348944, r8, 1.2400000095367432)
			r8 = fma(0.13888892223253665, r18, 1.1499999761581421)
			r22 = fma(0.18055554923176029, r18, 1.3700000047683716)
			r18 = (0.0 - r20)
			r20 = (r18 + r14)
			r14 = ((-1) * r7)
			r18 = exp2(r14)
			r14 = fma((-1.4426950199999999), r18, 1.4426950199999999)
			r18 = (0.0 - r14)
			r14 = (r18 + r7)
			r18 = (r14 * 2)
			r14 = (r18 * 0)
			r18 = (r14 * 0)
			r23 = (r14 * (-1))
			r24 = (r14 * 0)
			r14 = ((-1) * r7)
			r7 = exp2(r14)
			r14 = fma(r7, (-2), 2)
			r7 = fma(r14, r10, r18)
			r18 = fma(r14, r15, r23)
			r23 = fma(r14, r16, r24)
			r24 = (r3 >= 0)
			r14 = (r24 and 1.0 or 0.0)
			r24 = (r19 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r1 * (-1))
			r26 = exp2(r24)
			r24 = fma((-1.4426950199999999), r26, 1.4426950199999999)
			r26 = (0.0 - r24)
			r24 = (r1 + r26)
			r26 = (r24 * 2)
			r24 = (r26 * 0)
			r26 = (r24 * 0)
			r27 = (r24 * (-1))
			r28 = (r24 * 0)
			r24 = (r1 * (-1))
			r29 = exp2(r24)
			r24 = fma(r29, (-2), 2)
			r29 = (r19 > 0.0)
			r19 = (r29 and 1.0 or 0.0)
			r29 = fma(r24, r15, r27)
			r27 = fma(r24, r16, r28)
			r28 = fma(r24, r10, r26)
			r26 = r28
			r28 = r29
			r29 = r27
			if r9 then
				r9 = (r10 * r10)
				r27 = fma(r15, r15, r9)
				r9 = fma(r16, r16, r27)
				r27 = rsq(r9)
				r9 = (r27 * r10)
				r10 = (r27 * r15)
				r15 = (r27 * r16)
				r16 = fma(r9, (-0.0010000000474974513), r7)
				r9 = fma(r10, (-0.0010000000474974513), r18)
				r10 = fma(r15, (-0.0010000000474974513), r23)
				r26 = r16
				r28 = r9
				r29 = r10
			end
			r10 = (0.0 - r26)
			r26 = (r7 + r10)
			r10 = (r3 >= 0.11999999731779099)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r28)
			r28 = (r18 + r10)
			r10 = (0.0 - r29)
			r29 = (r23 + r10)
			r10 = (r26 * D[4][1])
			r16 = fma(r14, (-1), 1)
			r15 = fma(r14, (-1), 1)
			r27 = (0.0 - r9)
			r24 = fma(r14, r27, r14)
			r14 = (r26 * D[6][1])
			r27 = (r26 * D[5][1])
			r26 = fma(r28, D[4][2], r10)
			r10 = (0.0 - r25)
			r25 = (r10 + r19)
			r19 = fma(r11, r24, r15)
			r15 = fma(r28, D[6][2], r14)
			r14 = fma(r28, D[5][2], r27)
			r27 = fma(r29, D[4][3], r26)
			r26 = (r4 + r5)
			r28 = fma(r29, D[6][3], r15)
			r15 = fma(r29, D[5][3], r14)
			r29 = (0.0 + r27)
			r27 = (r5 + r2)
			r14 = (r3 >= 0.2800000011920929)
			r11 = (r14 and 1.0 or 0.0)
			r14 = (0.0 + r28)
			r28 = (0.0 + r15)
			r15 = (r29 * r29)
			r10 = fma(r26, 0.5, (-0.5))
			r26 = fma(r27, 0.5, (-0.5))
			r27 = r29
			r29 = r28
			r30 = r14
			r31 = (r4 + r2)
			r32 = fma(r28, r28, r15)
			r15 = (r10 * 0)
			r10 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = (r26 * 0)
			r26 = A.ScaleAttr[2]
			r35 = fma(r14, r14, r32)
			r32 = sqrt(r35)
			r35 = (r3 >= 1)
			r3 = (r35 and 1.0 or 0.0)
			r35 = fma(r31, 0.5, (-0.5))
			r31 = (0.0 - r11)
			r14 = fma(r9, r31, r9)
			r9 = fma(r13, r24, r16)
			r16 = (r20 * 0)
			r20 = (0.0 - r3)
			r13 = fma(r11, r20, r11)
			r11 = (r35 * 0)
			r35 = fma(r21, r14, r19)
			r19 = (r25 * 0)
			r25 = fma(r17, r14, r9)
			r17 = fma(r15, 2.0, 0)
			r15 = (r32 < 0.0010000000474974513)
			r32 = fma(r34, 2.0, 0)
			r34 = fma(r11, 2.0, 0)
			r11 = (0 * r12)
			r12 = fma(r22, r13, r35)
			r22 = (r16 * r10)
			r35 = (r19 * r28)
			if r15 then
				r15 = (r7 * D[5][1])
				r9 = (r7 * D[6][1])
				r14 = (r7 * D[4][1])
				r21 = fma(r18, D[5][2], r15)
				r15 = fma(r18, D[6][2], r9)
				r9 = fma(r18, D[4][2], r14)
				r14 = fma(r23, D[5][3], r21)
				r21 = fma(r23, D[6][3], r15)
				r15 = fma(r23, D[4][3], r9)
				r9 = (0.0 + r14)
				r14 = (0.0 + r21)
				r21 = (0.0 + r15)
				r27 = r21
				r29 = r9
				r30 = r14
			end
			r14 = (r27 * r27)
			r9 = A.ScaleAttr[4]
			r21 = fma(r22, (-2.0), r10)
			r10 = fma(r8, r13, r25)
			r8 = fma(r35, (-2.0), r28)
			r35 = (r17 * r16)
			r16 = (r4 + (-0.5))
			r4 = fma(r29, r29, r14)
			r14 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r13 = (r11 * r33)
			r22 = fma(r3, 1.25, r10)
			r10 = (r2 + (-0.5))
			r2 = fma(r35, (-2.0), r17)
			r17 = fma(r16, 0, r21)
			r21 = fma(r30, r30, r4)
			r4 = fma(r13, (-2.0), r33)
			r13 = rsq(r21)
			r21 = (r34 * r11)
			r11 = (r6 * r22)
			r22 = fma(r2, r1, r17)
			r2 = (r32 * r19)
			r19 = (r5 + (-0.5))
			r5 = fma(r10, 0, r4)
			r10 = fma(r21, (-2.0), r34)
			K[12] = (r11 * D[3][2])
			r11 = fma(r3, 1.5, r12)
			r12 = fma(r2, (-2.0), r32)
			r2 = fma(r19, 0, r8)
			r19 = (r13 * r29)
			r29 = (r13 * r30)
			r30 = (r13 * r27)
			r13 = fma(r7, r9, r14)
			r14 = fma(r18, r9, r28)
			r18 = (0.0 - W[16][3])
			r28 = (r19 * r18)
			r18 = (0.0 - W[16][1])
			r7 = (r29 * r18)
			r18 = fma(r23, r9, r25)
			r25 = fma(r10, r1, r5)
			r10 = cos(r22)
			r5 = (r11 * r26)
			r26 = fma(r12, r1, r2)
			r1 = sin(r22)
			r22 = (0.0 - W[16][2])
			r12 = (0.0 - r28)
			r28 = fma(r29, r22, r12)
			r22 = (0.0 - W[16][3])
			r12 = (0.0 - r7)
			r7 = fma(r30, r22, r12)
			r22 = (0.0 - W[16][2])
			r12 = (r30 * r22)
			K[7] = (r5 * D[3][3])
			r5 = (r28 * r28)
			r22 = cos(r25)
			r2 = (0.0 - W[16][1])
			r11 = (0.0 - r12)
			r12 = fma(r19, r2, r11)
			r11 = sin(r25)
			r25 = sin(r26)
			r2 = (r13 * D[5][1])
			r23 = cos(r26)
			r26 = (r13 * D[4][1])
			r9 = fma(r7, r7, r5)
			r5 = (r13 * D[6][1])
			r13 = fma(r12, r12, r9)
			r9 = fma(r14, D[6][2], r5)
			r5 = rsq(r13)
			r13 = fma(r14, D[5][2], r2)
			r2 = fma(r14, D[4][2], r26)
			r14 = (r25 * r1)
			r26 = (r10 * r23)
			r27 = (r10 * r22)
			r8 = (r1 * r23)
			r32 = (r22 * r1)
			r1 = (r25 * r10)
			r25 = (r22 * r23)
			r22 = fma(r11, r26, r14)
			r26 = (r19 * r27)
			r14 = (r12 * r5)
			r12 = (r28 * r5)
			r28 = (r7 * r5)
			r7 = (r30 * r27)
			r5 = (0.0 - r1)
			r1 = fma(r11, r8, r5)
			r5 = (r29 * r27)
			r27 = (r19 * r14)
			r8 = (r29 * r12)
			r23 = (r30 * r22)
			r10 = (0.0 - r11)
			r3 = fma(r12, r10, r7)
			r7 = (r30 * r28)
			r10 = (0.0 - r11)
			r21 = fma(r28, r10, r26)
			r26 = (0.0 - r27)
			r27 = fma(r29, r28, r26)
			r26 = (r29 * r22)
			r29 = (0.0 - r8)
			r8 = fma(r30, r14, r29)
			r29 = (r19 * r22)
			r22 = fma(r12, r25, r23)
			r23 = (0.0 - r11)
			r11 = fma(r14, r23, r5)
			K[10] = fma(r27, r32, r3)
			r3 = (0.0 - r7)
			r7 = fma(r19, r12, r3)
			K[13] = fma(r8, r32, r21)
			r21 = fma(r28, r25, r29)
			K[14] = fma(r27, r1, r22)
			r22 = fma(r18, D[4][3], r2)
			r2 = fma(r14, r25, r26)
			K[16] = fma(r7, r32, r11)
			K[15] = fma(r8, r1, r21)
			r21 = fma(r18, D[5][3], r13)
			K[8] = (r22 + D[4][4])
			K[9] = fma(r7, r1, r2)
			r2 = fma(r18, D[6][3], r9)
			K[17] = (r21 + D[5][4])
			K[11] = (r2 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = (K[12] * r5)
			r5 = fma(0.5, 1, r9)
			r9 = (K[7] * r5)
			r5 = (K[10] * r9)
			r7 = (K[13] * r9)
			r6 = fma(r8, K[14], r5)
			r5 = (K[16] * r9)
			r9 = fma(r8, K[15], r7)
			r7 = (K[8] + r6)
			r6 = fma(r8, K[9], r5)
			r5 = (K[17] + r9)
			r9 = (0.0 + r7)
			r7 = (K[11] + r6)
			r6 = (0.0 + r5)
			r5 = (r9 * W[0][1])
			r8 = (r9 * W[1][1])
			r10 = (r9 * W[2][1])
			r11 = (0.0 + r7)
			r7 = (r9 * W[9][1])
			r12 = fma(r6, W[0][2], r5)
			r5 = fma(r6, W[1][2], r8)
			r8 = fma(r6, W[2][2], r10)
			r10 = (r9 * W[3][1])
			r13 = fma(r6, W[9][2], r7)
			r7 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[1][3], r5)
			r5 = fma(r11, W[2][3], r8)
			r8 = fma(r6, W[3][2], r10)
			r10 = fma(r11, W[9][3], r13)
			r13 = (r7 + W[0][4])
			r7 = (r12 + W[1][4])
			r12 = (r5 + W[2][4])
			r5 = fma(r11, W[3][3], r8)
			r8 = (r10 + W[9][4])
			r10 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0)
			r12 = (r5 + W[3][4])
			r5 = fma(r7, W[7][2], r10)
			r10 = fma(r7, W[6][2], r14)
			r7 = (r9 * W[8][1])
			r14 = (r9 * W[11][1])
			r9 = fma(r13, W[7][3], r5)
			r5 = fma(r13, W[6][3], r10)
			r10 = fma(r6, W[8][2], r7)
			r7 = fma(r6, W[11][2], r14)
			r6 = fma(r12, W[7][4], r9)
			r9 = fma(r12, W[6][4], r5)
			r12 = (1.0 / r6)
			r6 = fma(r11, W[8][3], r10)
			r10 = fma(r11, W[11][3], r7)
			r11 = (r6 + W[8][4])
			r6 = (r10 + W[11][4])
			r10 = (r9 * r12)
			r12 = (r10 * r6)
			r2 = r11
			r3 = r8
			r1 = r12
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

