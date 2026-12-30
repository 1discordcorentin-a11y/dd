-- oink.industries
-- lua source: lua/zarev/vp/za0059/ew0059_blizzard__f_aura.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[13] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[22] = r10
			else
				K[22] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[17] = r10
			else
				K[17] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[14] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[26] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[13] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[25] = r2
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[14] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[15] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[23] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[21] = r2
			else
				K[21] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[15] = r2
			end
			if (not r9) then
				K[23] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 + r9)
			r12 = (r9 + r2)
			r11 = (r4 + r2)
			r8 = fma(r13, 0.5, (-0.5))
			r13 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r9 * 2.0)
			r5 = (r8 * 0)
			r8 = (r4 * 2.0)
			r10 = floor(r11)
			r11 = floor(r8)
			r8 = (r2 * 2.0)
			r7 = (r3 + 0)
			r6 = floor(r8)
			r8 = (r11 < 0.0)
			r15 = (r8 and 1.0 or 0.0)
			r8 = (r11 > 0.0)
			r11 = (r8 and 1.0 or 0.0)
			r8 = (r10 < 0.0)
			r16 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.41999998688697815))
			r17 = (0.0 - r15)
			r15 = (r17 + r11)
			r17 = (r3 + (-0.25))
			r11 = (r10 > 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = fma(r7, 1.7200000286102295, 0.30000001192092896)
			r18 = (r6 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r7, 1.7200000286102295, 0.30000001192092896)
			r20 = (r6 > 0.0)
			r6 = (r20 and 1.0 or 0.0)
			r20 = fma(r7, 1.7200000286102295, 0.30000001192092896)
			r7 = fma(r8, 0.25862064270145507, 0.85000002384185791)
			r21 = fma(r8, 0.25862064270145507, 0.85000002384185791)
			r22 = fma(r8, 0.25862064270145507, 0.85000002384185791)
			r8 = (0.0 - r16)
			r16 = (r8 + r10)
			r10 = fma(0.70588243543896112, r17, 0.73000001907348633)
			r8 = fma(0.70588243543896112, r17, 0.73000001907348633)
			r23 = fma(0.70588243543896112, r17, 0.73000001907348633)
			r17 = (0.0 - r19)
			r19 = (r17 + r6)
			r17 = (r3 >= 0)
			r6 = (r17 and 1.0 or 0.0)
			r17 = (r3 >= 0.25)
			r24 = (r17 and 1.0 or 0.0)
			r17 = (r13 * 0)
			r13 = (r12 * 0)
			r12 = fma(r6, (-0.30000001192092896), 0.30000001192092896)
			r25 = fma(r6, (-0.30000001192092896), 0.30000001192092896)
			r26 = fma(r6, (-0.30000001192092896), 0.30000001192092896)
			r27 = (0.0 - r24)
			r28 = fma(r6, r27, r6)
			r27 = fma(r5, 2.0, 0)
			r5 = (r3 >= 0.41999998688697815)
			r6 = (r5 and 1.0 or 0.0)
			r5 = (r16 * 0)
			r16 = A.ScaleAttr[4]
			r29 = fma(r11, r28, r12)
			r12 = A.ScaleAttr[2]
			r11 = fma(r18, r28, r25)
			r18 = fma(r20, r28, r26)
			r20 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r25 = (0.0 - r6)
			r30 = fma(r24, r25, r24)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = fma(r13, 2.0, 0)
			r13 = fma(r23, r30, r18)
			r18 = fma(r10, r30, r29)
			r29 = fma(r8, r30, r11)
			r11 = A.ScaleAttr[3]
			r8 = (0.0 - r3)
			r30 = fma(r6, r8, r6)
			r6 = (r27 * r5)
			r8 = (r19 * 0)
			r19 = (r15 * 0)
			r15 = fma(r17, 2.0, 0)
			r17 = fma(r7, r30, r18)
			r7 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r23 = fma(r21, r30, r29)
			r29 = fma(r22, r30, r13)
			r30 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r21 = fma(r6, (-2.0), r27)
			r6 = (r1 + D[2][4])
			r27 = (r15 * r8)
			r24 = (r5 * r20)
			r5 = (r8 * r28)
			r8 = (r25 * r19)
			r31 = (r19 * r26)
			r19 = (r6 * r6)
			r32 = fma(r27, (-2.0), r15)
			r15 = fma(r24, (-2.0), r20)
			r24 = fma(r3, 1, r23)
			r23 = fma(r8, (-2.0), r25)
			r8 = fma(r5, (-2.0), r28)
			r28 = (r19 * 0)
			r19 = fma(r3, 1, r17)
			r17 = fma(r3, 1, r29)
			r3 = fma(r31, (-2.0), r26)
			r26 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = (r2 + (-0.5))
			r2 = (r28 * 0.5)
			r31 = (r2 * (-1))
			r2 = (r28 * 0.5)
			r29 = (r2 * 0)
			r2 = (r28 * 0.5)
			r28 = (r2 * 0)
			r2 = fma(r4, 0, r8)
			r4 = fma(r26, 0, r15)
			r26 = fma(r9, 0, r3)
			r3 = (r14 * r19)
			r14 = fma(r6, r7, r28)
			r28 = (r17 * r11)
			r17 = fma(r32, r1, r2)
			r32 = fma(r21, r1, r4)
			r21 = fma(r23, r1, r26)
			K[30] = (r3 * D[3][2])
			r3 = (r24 * r12)
			r24 = fma(r14, r16, r30)
			K[27] = (r28 * D[3][4])
			r28 = fma(r6, r18, r31)
			r18 = fma(r6, r10, r29)
			r6 = cos(r21)
			K[12] = (r3 * D[3][3])
			r3 = cos(r32)
			r29 = sin(r32)
			r32 = sin(r21)
			r21 = fma(r28, r16, r22)
			r28 = sin(r17)
			r22 = fma(r18, r16, r13)
			r18 = cos(r17)
			r17 = (r24 * D[6][1])
			r16 = (r24 * D[4][1])
			r13 = (r24 * D[5][1])
			r24 = fma(r21, D[6][2], r17)
			r17 = fma(r21, D[4][2], r16)
			r16 = fma(r21, D[5][2], r13)
			K[24] = (r6 * r3)
			r13 = (r3 * r28)
			r21 = (r3 * r18)
			r3 = (r29 * r18)
			K[20] = (r6 * r29)
			r10 = (r29 * r28)
			K[28] = (r6 * r28)
			K[7] = (r6 * r18)
			K[8] = (0.0 - r32)
			r6 = (0.0 - r13)
			K[29] = fma(r32, r3, r6)
			r6 = (0.0 - r3)
			K[11] = fma(r32, r13, r6)
			K[10] = fma(r32, r21, r10)
			r6 = fma(r22, D[6][3], r24)
			K[9] = fma(r32, r10, r21)
			r10 = fma(r22, D[4][3], r17)
			r17 = fma(r22, D[5][3], r16)
			K[18] = (r10 + D[4][4])
			K[16] = (r17 + D[5][4])
			K[19] = (r6 + D[6][4])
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
			r5 = fma(0.5, (-0.029999999329447746), r6)
			r6 = (K[30] * r8)
			r8 = (K[27] * r7)
			r7 = (K[12] * r5)
			r5 = (r7 * K[8])
			r9 = fma(r6, K[7], r5)
			r5 = (r7 * K[24])
			r10 = (r7 * K[20])
			r11 = fma(K[28], r8, r9)
			r9 = fma(r6, K[10], r5)
			r5 = (0.0 * r7)
			r7 = fma(r6, K[29], r10)
			r10 = (0.0 + r11)
			r11 = fma(K[11], r8, r9)
			r9 = fma(0.0, r6, r5)
			r6 = fma(K[9], r8, r7)
			r7 = (r10 * K[22])
			r5 = (0.0 + r11)
			r11 = fma(0.0, r8, r9)
			r9 = (r10 * K[17])
			r8 = (r10 * K[13])
			r10 = (0.0 + r6)
			r6 = fma(r5, K[14], r7)
			r7 = fma(r5, K[26], r9)
			r9 = fma(r5, K[25], r8)
			r8 = (r11 + 1.0)
			r11 = fma(r10, K[23], r6)
			r6 = fma(r10, K[21], r7)
			r7 = fma(K[18], r8, r11)
			r11 = fma(r10, K[15], r9)
			r9 = fma(K[16], r8, r6)
			r6 = (r7 * W[9][1])
			r10 = (r7 * W[11][1])
			r5 = fma(K[19], r8, r11)
			r8 = (r7 * W[8][1])
			r11 = fma(r9, W[9][2], r6)
			r6 = (r7 * W[10][1])
			r7 = fma(r9, W[11][2], r10)
			r10 = fma(r9, W[8][2], r8)
			r8 = fma(r5, W[9][3], r11)
			r11 = fma(r9, W[10][2], r6)
			r6 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[8][3], r10)
			r10 = (r8 + W[9][4])
			r8 = fma(r5, W[10][3], r11)
			r5 = (r7 + W[8][4])
			r7 = (r6 + W[11][4])
			r6 = (r8 + W[10][4])
			r4 = r5
			r2 = r10
			r1 = r6
			r3 = r7
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

