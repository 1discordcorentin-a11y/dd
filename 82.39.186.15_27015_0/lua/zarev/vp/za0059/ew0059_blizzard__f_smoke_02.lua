-- oink.industries
-- lua source: lua/zarev/vp/za0059/ew0059_blizzard__f_smoke_02.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r13 = (r5 > 0.0)
			r5 = r9
			if r11 then
				r9 = rsq(r2)
				r2 = r9
			else
				r2 = 0
			end
			r9 = r2
			if (not r11) then
				r9 = 0
			end
			K[27] = r9
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r13 then
				r14 = rsq(r10)
				r5 = r14
			end
			r14 = r5
			if r11 then
				r5 = (r9 * D[8][1])
				K[22] = r5
			else
				K[22] = 0
			end
			if r11 then
				r5 = (r9 * D[9][1])
				K[12] = r5
			else
				K[12] = 0
			end
			if r12 then
				r5 = (r8 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[16] = r10
			if r12 then
				r10 = (r8 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r7 + r6)
			K[15] = r5
			if r11 then
				r11 = (r9 * D[10][1])
				K[27] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[24] = r2
			if (not r12) then
				K[24] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r12) then
				K[16] = 0
			end
			if (not r13) then
				r14 = 0
			end
			K[17] = r14
			if r13 then
				r12 = (r14 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[23] = r2
			if r13 then
				r2 = (r14 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r13 then
				r2 = (r14 * D[10][3])
				K[17] = r2
			end
			if (not r13) then
				K[23] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r14 = (r4 + r13)
			r12 = (r13 + r2)
			r11 = (r4 + r2)
			r8 = fma(r14, 0.5, (-0.5))
			r14 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r9 = floor(r11)
			r11 = (r2 * 2.0)
			r5 = floor(r11)
			r11 = (r13 * 2.0)
			r6 = floor(r11)
			r11 = (r9 < 0.0)
			r7 = (r11 and 1.0 or 0.0)
			r11 = (r9 > 0.0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r15 = (r3 + (-0.25))
			r16 = (0.0 - r7)
			r7 = (r16 + r9)
			r16 = fma(r11, 1.7200000286102295, 0.30000001192092896)
			r9 = fma(r11, 1.7200000286102295, 0.30000001192092896)
			r17 = fma(r11, 1.7200000286102295, 0.30000001192092896)
			r11 = (r5 < 0.0)
			r18 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.41999998688697815))
			r19 = (r6 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(0.70588243543896112, r15, 0.73000001907348633)
			r21 = (r5 > 0.0)
			r5 = (r21 and 1.0 or 0.0)
			r21 = fma(0.70588243543896112, r15, 0.73000001907348633)
			r22 = (r6 > 0.0)
			r6 = (r22 and 1.0 or 0.0)
			r22 = fma(0.70588243543896112, r15, 0.73000001907348633)
			r15 = fma(r11, 0.25862064270145507, 0.85000002384185791)
			r23 = fma(r11, 0.25862064270145507, 0.85000002384185791)
			r24 = fma(r11, 0.25862064270145507, 0.85000002384185791)
			r11 = (0.0 - r18)
			r18 = (r11 + r5)
			r11 = (0.0 - r20)
			r20 = (r11 + r6)
			r11 = (r3 >= 0)
			r6 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.25)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r8 * 0)
			r8 = fma(r6, (-0.30000001192092896), 0.30000001192092896)
			r25 = fma(r6, (-0.30000001192092896), 0.30000001192092896)
			r26 = (r14 * 0)
			r14 = (r12 * 0)
			r12 = fma(r6, (-0.30000001192092896), 0.30000001192092896)
			r27 = (0.0 - r5)
			r28 = fma(r6, r27, r6)
			r6 = fma(r11, 2.0, 0)
			r11 = fma(r26, 2.0, 0)
			r26 = fma(r14, 2.0, 0)
			r14 = (r3 >= 0.41999998688697815)
			r27 = (r14 and 1.0 or 0.0)
			r14 = fma(r16, r28, r8)
			r8 = fma(r9, r28, r25)
			r9 = fma(r17, r28, r12)
			r17 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r25 = (r7 * 0)
			r7 = (0.0 - r27)
			r16 = fma(r5, r7, r5)
			r5 = (r20 * 0)
			r20 = A.ScaleAttr[4]
			r7 = (r3 >= 1)
			r3 = (r7 and 1.0 or 0.0)
			r7 = (r18 * 0)
			r18 = A.ScaleAttr[2]
			r29 = fma(r19, r16, r14)
			r14 = fma(r22, r16, r9)
			r9 = fma(r21, r16, r8)
			r8 = A.ScaleAttr[3]
			r21 = (0.0 - r3)
			r16 = fma(r27, r21, r27)
			r27 = (r6 * r5)
			r21 = (r11 * r7)
			r22 = fma(r15, r16, r29)
			r15 = fma(r23, r16, r9)
			r9 = fma(r24, r16, r14)
			r24 = A.LocalVecAttr[1]
			r14 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r23 = fma(r27, (-2.0), r6)
			r27 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r19 = (r1 + D[2][4])
			r30 = (r26 * r25)
			r31 = (r25 * r12)
			r25 = (r5 * r17)
			r5 = (r7 * r28)
			r7 = fma(r21, (-2.0), r11)
			r11 = (r19 * r19)
			r21 = fma(r30, (-2.0), r26)
			r26 = fma(r31, (-2.0), r12)
			r12 = fma(r25, (-2.0), r17)
			r17 = fma(r5, (-2.0), r28)
			r28 = fma(r3, 1, r15)
			r15 = (r11 * 0)
			r11 = fma(r3, 1, r22)
			r22 = fma(r3, 1, r9)
			r3 = (r4 + (-0.5))
			r4 = (r13 + (-0.5))
			r13 = (r2 + (-0.5))
			r2 = (r15 * 0.5)
			r9 = (r2 * (-1))
			r2 = (r15 * 0.5)
			r5 = (r2 * 0)
			r2 = (r15 * 0.5)
			r15 = (r2 * 0)
			r2 = fma(r4, 0, r17)
			r4 = fma(r3, 0, r12)
			r3 = fma(r13, 0, r26)
			r26 = (r10 * r11)
			r11 = (r22 * r8)
			r22 = fma(r19, r24, r15)
			r15 = fma(r7, r1, r2)
			r7 = fma(r23, r1, r4)
			r4 = fma(r21, r1, r3)
			r1 = fma(r19, r14, r9)
			r9 = (r28 * r18)
			K[9] = (r26 * D[3][2])
			K[8] = (r11 * D[3][4])
			r11 = fma(r22, r20, r27)
			r27 = sin(r7)
			r22 = fma(r19, r16, r5)
			r19 = sin(r15)
			r16 = cos(r7)
			r7 = cos(r15)
			K[13] = (r9 * D[3][3])
			r9 = cos(r4)
			r15 = fma(r1, r20, r6)
			r6 = sin(r4)
			r4 = (r11 * D[6][1])
			r1 = (r11 * D[4][1])
			r5 = (r11 * D[5][1])
			r11 = fma(r22, r20, r29)
			r22 = fma(r15, D[6][2], r4)
			r4 = fma(r15, D[4][2], r1)
			r1 = fma(r15, D[5][2], r5)
			r5 = (r16 * r19)
			r15 = (r27 * r7)
			K[19] = (r9 * r16)
			r29 = (r16 * r7)
			r16 = (r27 * r19)
			K[20] = (r9 * r27)
			K[29] = (r9 * r7)
			K[30] = (0.0 - r6)
			r7 = (0.0 - r5)
			K[25] = fma(r6, r15, r7)
			K[26] = (r9 * r19)
			r19 = (0.0 - r15)
			K[28] = fma(r6, r5, r19)
			K[11] = fma(r6, r29, r16)
			K[10] = fma(r6, r16, r29)
			r16 = fma(r11, D[6][3], r22)
			r22 = fma(r11, D[4][3], r4)
			r4 = fma(r11, D[5][3], r1)
			K[21] = (r22 + D[4][4])
			K[14] = (r4 + D[5][4])
			K[18] = (r16 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r6 = (K[9] * r8)
			r8 = (K[8] * r7)
			r7 = (K[13] * r5)
			r5 = (r7 * K[30])
			r9 = (r7 * K[19])
			r10 = fma(r6, K[29], r5)
			r5 = (0.0 * r7)
			r11 = fma(r6, K[11], r9)
			r9 = (r7 * K[20])
			r7 = fma(K[26], r8, r10)
			r10 = fma(0.0, r6, r5)
			r5 = fma(K[28], r8, r11)
			r11 = fma(r6, K[25], r9)
			r6 = (0.0 + r7)
			r7 = (0.0 + r5)
			r5 = fma(K[10], r8, r11)
			r11 = (r6 * K[22])
			r9 = (r6 * K[12])
			r12 = (r6 * K[27])
			r6 = fma(0.0, r8, r10)
			r10 = (0.0 + r5)
			r5 = fma(r7, K[16], r11)
			r11 = fma(r7, K[15], r9)
			r9 = fma(r7, K[24], r12)
			r7 = (r6 + 1.0)
			r6 = fma(r10, K[23], r5)
			r5 = fma(r10, K[7], r11)
			r11 = fma(r10, K[17], r9)
			r10 = fma(K[21], r7, r6)
			r6 = fma(K[14], r7, r5)
			r5 = (r10 * W[9][1])
			r9 = fma(K[18], r7, r11)
			r7 = (r10 * W[8][1])
			r11 = (r10 * W[11][1])
			r12 = fma(r6, W[9][2], r5)
			r5 = (r10 * W[10][1])
			r10 = fma(r6, W[8][2], r7)
			r7 = fma(r6, W[11][2], r11)
			r11 = fma(r9, W[9][3], r12)
			r12 = fma(r6, W[10][2], r5)
			r5 = fma(r9, W[8][3], r10)
			r10 = fma(r9, W[11][3], r7)
			r7 = (r11 + W[9][4])
			r11 = fma(r9, W[10][3], r12)
			r9 = (r5 + W[8][4])
			r5 = (r10 + W[11][4])
			r10 = (r11 + W[10][4])
			r4 = r9
			r2 = r7
			r1 = r10
			r3 = r5
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

