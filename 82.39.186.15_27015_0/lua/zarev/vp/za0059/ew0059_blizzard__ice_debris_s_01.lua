-- oink.industries
-- lua source: lua/zarev/vp/za0059/ew0059_blizzard__ice_debris_s_01.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42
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
			r5 = A.LocalDiffAttr[1]
			r2 = A.LocalDiffAttr[2]
			r7 = A.LocalDiffAttr[3]
			r8 = A.RandomAttr[2]
			r9 = A.RandomAttr[3]
			r10 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r13 = (r5 * D[4][1])
			r14 = (r5 * D[6][1])
			r15 = (r5 * D[5][1])
			r5 = (r4 + r8)
			r16 = fma(r2, D[4][2], r13)
			r13 = (r8 + r9)
			r17 = (r4 + r9)
			r18 = fma(r5, 0.5, (-0.5))
			r5 = fma(r2, D[6][2], r14)
			r14 = fma(r13, 0.5, (-0.5))
			r13 = (r10 * D[6][1])
			r19 = (r10 * D[4][1])
			r20 = (r10 * D[5][1])
			r10 = fma(r17, 0.5, (-0.5))
			r17 = fma(r2, D[5][2], r15)
			r15 = fma(r11, D[6][2], r13)
			r13 = fma(r11, D[4][2], r19)
			r19 = fma(r11, D[5][2], r20)
			r11 = (r4 * 2.0)
			r20 = floor(r11)
			r11 = fma(r12, D[6][3], r15)
			r15 = fma(r12, D[4][3], r13)
			r13 = (r3 + 0)
			r2 = (r8 * 2.0)
			r21 = (r20 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(r12, D[5][3], r19)
			r12 = (r20 > 0.0)
			r20 = (r12 and 1.0 or 0.0)
			r12 = fma(r7, D[6][3], r5)
			r5 = floor(r2)
			r2 = fma(14.333333892126891, r13, 0)
			r19 = fma(r7, D[5][3], r17)
			r17 = (0.0 - r22)
			r22 = (r17 + r20)
			r17 = (r9 * 2.0)
			r20 = fma(r7, D[4][3], r16)
			r7 = floor(r17)
			r17 = (r3 + (-0.11999999731779099))
			r16 = (r3 + (-0.87000000476837158))
			r23 = (r5 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(14.333333892126891, r13, 0)
			r25 = (r5 > 0.0)
			r5 = (r25 and 1.0 or 0.0)
			r25 = fma((-5.8333327745398798), r17, 1.7200000286102295)
			r26 = fma((-5.8333327745398798), r17, 1.7200000286102295)
			r27 = fma((-5.8333327745398798), r17, 1.7200000286102295)
			r17 = (r3 + (-0.18000000715255737))
			r28 = fma((-7.6153849680748342), r16, 0.99000000953674316)
			r29 = fma(14.333333892126891, r13, 0)
			r13 = (r3 + (-0.68000000715255737))
			r30 = (r7 < 0.0)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (0.0 - r24)
			r24 = (r30 + r5)
			r5 = (r7 > 0.0)
			r7 = (r5 and 1.0 or 0.0)
			r5 = fma((-0.22000002861022949), r17, 1.3700000047683716)
			r30 = fma((-0.22000002861022949), r17, 1.3700000047683716)
			r32 = fma((-0.22000002861022949), r17, 1.3700000047683716)
			r17 = (r3 >= 0)
			r33 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r31)
			r31 = (r17 + r7)
			r17 = fma((-1.4210525490240367), r13, 1.2599999904632568)
			r7 = fma((-1.4210525490240367), r13, 1.2599999904632568)
			r34 = fma((-1.4210525490240367), r13, 1.2599999904632568)
			r13 = (r3 >= 0.11999999731779099)
			r35 = (r13 and 1.0 or 0.0)
			r13 = fma((-7.6153849680748342), r16, 0.99000000953674316)
			r36 = (r18 * 0)
			r18 = (r14 * 0)
			r14 = (r10 * 0)
			r10 = fma(r33, 0, 0)
			r37 = fma(r33, 0, 0)
			r38 = fma(r33, 0, 0)
			r39 = (0.0 - r33)
			r40 = fma(r35, r39, r33)
			r33 = fma((-7.6153849680748342), r16, 0.99000000953674316)
			r16 = fma(r36, 2.0, 0)
			r36 = fma(r18, 2.0, 0.87266463041305542)
			r18 = fma(r14, 2.0, 0)
			r14 = fma(r2, r40, r38)
			r38 = A.InitRotateAttr[1]
			r2 = A.InitRotateAttr[2]
			r39 = A.InitRotateAttr[3]
			r41 = (r3 >= 0.18000000715255737)
			r42 = (r41 and 1.0 or 0.0)
			r41 = fma(r23, r40, r37)
			r23 = fma(r29, r40, r10)
			r10 = (r24 * 0)
			r24 = (r3 >= 0.68000000715255737)
			r29 = (r24 and 1.0 or 0.0)
			r24 = (0 * r22)
			r22 = (0.0 - r42)
			r40 = fma(r35, r22, r35)
			K[11] = (r21 + D[5][4])
			r21 = (0.0 - r29)
			r22 = fma(r42, r21, r42)
			r42 = fma(r25, r40, r41)
			r41 = fma(r26, r40, r14)
			r14 = fma(r27, r40, r23)
			r40 = (r31 * 0)
			r31 = (0.0 - W[17][2])
			r27 = (K[11] + r31)
			r31 = fma(r5, r22, r42)
			r42 = fma(r30, r22, r41)
			r41 = (r18 * r24)
			r30 = (r10 * r38)
			r5 = (r36 * r40)
			r23 = fma(r32, r22, r14)
			r22 = fma(r30, (-2.0), r38)
			r38 = fma(r5, (-2.0), r36)
			K[12] = (r15 + D[4][4])
			r15 = (r16 * r10)
			r10 = fma(r41, (-2.0), r18)
			r18 = (r40 * r2)
			r40 = (r24 * r39)
			r24 = (0.0 - W[17][1])
			r41 = (K[12] + r24)
			r24 = fma(r15, (-2.0), r16)
			r15 = fma(r18, (-2.0), r2)
			r2 = fma(r40, (-2.0), r39)
			r39 = (r41 * r41)
			r41 = fma(r27, r27, r39)
			r39 = (r3 >= 0.87000000476837158)
			r27 = (r39 and 1.0 or 0.0)
			r39 = (0.0 - r27)
			r40 = fma(r29, r39, r29)
			r39 = fma(r17, r40, r31)
			r17 = (r8 + (-0.5))
			K[7] = (r11 + D[6][4])
			r11 = fma(r7, r40, r42)
			r7 = fma(r34, r40, r23)
			r40 = fma(r17, 6.2831854820251465, r15)
			r15 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = (0.0 - W[17][3])
			r17 = (K[7] + r9)
			r9 = fma(r15, 6.2831854820251465, r22)
			r15 = fma(r4, 6.2831854820251465, r2)
			r4 = fma(r17, r17, r41)
			r41 = (r3 >= 1)
			r3 = (r41 and 1.0 or 0.0)
			r41 = (0.0 + r20)
			r20 = (0.0 + r12)
			r12 = (0.0 + r19)
			r19 = (r41 * r41)
			r17 = (0.0 - r3)
			r2 = fma(r27, r17, r27)
			r27 = (r20 + 9.99999997E-07)
			r20 = fma(r12, r12, r19)
			r19 = fma(r27, r27, r20)
			r20 = sqrt(r4)
			r4 = fma(r28, r2, r39)
			r39 = rsq(r19)
			r19 = fma(r38, r1, r40)
			r38 = A.ScaleAttr[3]
			r40 = fma(r13, r2, r11)
			r13 = fma(r10, r1, r15)
			r10 = fma(r24, r1, r9)
			r24 = A.ScaleAttr[2]
			r1 = fma(r33, r2, r7)
			r33 = (r27 * r39)
			r27 = fma(r3, 0, r4)
			r4 = fma(r3, 0, r40)
			r40 = fma(r3, 0, r1)
			r3 = mn(r20, 2)
			r20 = (r40 * r38)
			K[15] = (r3 * 0.5)
			r3 = cos(r10)
			r40 = (r6 * r27)
			r6 = cos(r13)
			r27 = (r4 * r24)
			r24 = sin(r10)
			r10 = sin(r19)
			r4 = cos(r19)
			r19 = sin(r13)
			r13 = (r24 * r10)
			r38 = (r6 * r24)
			r1 = (r24 * r4)
			r24 = (r4 * r3)
			r2 = (r6 * r4)
			r4 = (r3 * r10)
			r7 = (r12 * r39)
			r12 = (r6 * r3)
			K[10] = (r40 * D[3][2])
			r40 = (r6 * r10)
			K[22] = (r27 * D[3][3])
			r27 = (0.0 - r4)
			r6 = fma(r19, r1, r27)
			r27 = (0.0 - r1)
			r1 = fma(r19, r4, r27)
			r27 = (0.0 - W[16][3])
			r4 = (r7 * r27)
			K[21] = (r20 * D[3][4])
			r20 = fma(r19, r24, r13)
			r27 = fma(r19, r13, r24)
			r13 = (r41 * r39)
			r41 = (0.0 - W[16][1])
			r39 = (r33 * r41)
			r41 = (0.0 - W[16][2])
			r24 = (0.0 - r4)
			r4 = fma(r33, r41, r24)
			r24 = (0.0 - W[16][2])
			r41 = (r13 * r24)
			r24 = (0.0 - W[16][3])
			r10 = (0.0 - r39)
			r39 = fma(r13, r24, r10)
			r10 = (r4 * r4)
			r24 = (0.0 - W[16][1])
			r3 = (0.0 - r41)
			r41 = fma(r7, r24, r3)
			r24 = fma(r39, r39, r10)
			r10 = fma(r41, r41, r24)
			r24 = rsq(r10)
			r10 = (r7 * r12)
			r3 = (r4 * r24)
			r4 = (r39 * r24)
			r39 = (r41 * r24)
			r41 = (r13 * r12)
			r24 = (r33 * r12)
			r12 = (r13 * r20)
			r9 = (r7 * r20)
			r15 = (r33 * r20)
			r20 = (0.0 - r19)
			r11 = fma(r4, r20, r10)
			r20 = (0.0 - r19)
			r10 = fma(r3, r20, r41)
			r20 = (0.0 - r19)
			r19 = fma(r39, r20, r24)
			r24 = fma(r3, r2, r12)
			r12 = fma(r4, r2, r9)
			r9 = fma(r39, r2, r15)
			r15 = (r13 * r1)
			r2 = (r7 * r1)
			r20 = (r33 * r1)
			r1 = fma(r3, r40, r15)
			r15 = fma(r39, r40, r20)
			r20 = fma(r4, r40, r2)
			r2 = (r7 * r39)
			r40 = (r33 * r3)
			r41 = (r13 * r4)
			r28 = (0.0 - r2)
			r2 = fma(r33, r4, r28)
			r4 = (0.0 - r40)
			r40 = fma(r13, r39, r4)
			r39 = (0.0 - r41)
			r41 = fma(r7, r3, r39)
			K[17] = fma(r2, r27, r1)
			K[9] = fma(r2, r6, r24)
			K[8] = fma(r40, r6, r12)
			K[16] = fma(r41, r6, r9)
			K[18] = fma(r41, r38, r19)
			K[19] = fma(r41, r27, r15)
			K[20] = fma(r40, r38, r11)
			K[13] = fma(r2, r38, r10)
			K[14] = fma(r40, r27, r20)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[10] * r8)
			r8 = (K[21] * r7)
			r7 = (K[22] * r5)
			r5 = (K[13] * r7)
			r9 = (K[20] * r7)
			r10 = (K[18] * r7)
			r7 = fma(K[8], r6, r9)
			r9 = fma(K[9], r6, r5)
			r5 = fma(K[16], r6, r10)
			r10 = fma(K[14], r8, r7)
			r7 = fma(K[17], r8, r9)
			r9 = fma(K[19], r8, r5)
			r8 = (0.0 + r7)
			r7 = (0.0 + r10)
			r10 = (0.0 + r9)
			r9 = fma(K[15], r8, K[12])
			r8 = fma(K[15], r7, K[11])
			r7 = fma(K[15], r10, K[7])
			r10 = (r9 * W[10][1])
			r5 = (r9 * W[8][1])
			r6 = (r9 * W[11][1])
			r11 = (r9 * W[9][1])
			r9 = fma(r8, W[10][2], r10)
			r10 = fma(r8, W[8][2], r5)
			r5 = fma(r8, W[11][2], r6)
			r6 = fma(r8, W[9][2], r11)
			r8 = fma(r7, W[10][3], r9)
			r9 = fma(r7, W[8][3], r10)
			r10 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[9][3], r6)
			r6 = (r8 + W[10][4])
			r8 = (r9 + W[8][4])
			r9 = (r10 + W[11][4])
			r10 = (r5 + W[9][4])
			r4 = r8
			r2 = r10
			r1 = r6
			r3 = r9
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

