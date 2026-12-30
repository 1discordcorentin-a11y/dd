-- oink.industries
-- lua source: lua/zarev/vp/za0370/ew0370_bullet__wind_wh.lua
local H = ...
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
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r6)
			r9 = mn(0.0, r4)
			r10 = sqrt(r8)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r5 > 0.0)
			r5 = (r10 > 0.0)
			if r11 then
				r10 = rsq(r2)
				r2 = r10
			else
				r2 = 0
			end
			r10 = r2
			if (not r11) then
				r10 = 0
			end
			K[12] = r10
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if r5 then
				r13 = rsq(r8)
				r8 = r13
			else
				r8 = 0
			end
			r13 = r8
			if r11 then
				r8 = (r10 * D[8][1])
				K[24] = r8
			else
				K[24] = 0
			end
			if r11 then
				r8 = (r10 * D[9][1])
				K[18] = r8
			else
				K[18] = 0
			end
			if r12 then
				r8 = (r6 * D[8][2])
				r14 = r8
			else
				r14 = 0
			end
			K[13] = r14
			if r12 then
				r14 = (r6 * D[9][2])
				r8 = r14
			else
				r8 = 0
			end
			r14 = (r9 + r7)
			K[23] = r8
			if r11 then
				r11 = (r10 * D[10][1])
				K[12] = r11
			end
			if r12 then
				r11 = (r6 * D[10][2])
				r2 = r11
			end
			K[21] = r2
			if (not r12) then
				K[21] = 0
			end
			if (not r12) then
				K[23] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r5) then
				r13 = 0
			end
			K[14] = r13
			if r5 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[9] = r2
			if r5 then
				r2 = (r13 * D[9][3])
				K[20] = r2
			else
				K[20] = 0
			end
			if r5 then
				r2 = (r13 * D[10][3])
				K[14] = r2
			end
			if (not r5) then
				K[9] = 0
			end
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 * 2.0)
			r12 = (r4 + r5)
			r11 = (r5 + r2)
			r6 = (r4 + r2)
			r10 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r6, 0.5, (-0.5))
			r6 = floor(r13)
			r13 = (r3 >= 0)
			r8 = (r13 and 1.0 or 0.0)
			r13 = (r2 * 2.0)
			r9 = floor(r13)
			r13 = (r5 * 2.0)
			r7 = floor(r13)
			r13 = (r3 + (-0.20000000298023224))
			r15 = (r6 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r8, (-1.559999942779541), 1.559999942779541)
			r17 = (r6 > 0.0)
			r6 = (r17 and 1.0 or 0.0)
			r17 = (r3 + 0)
			r18 = fma(r13, 0.39285721318150402, 1.7999999523162842)
			r19 = fma(r13, 0.39285721318150402, 1.7999999523162842)
			r20 = fma(r13, 0.39285721318150402, 1.7999999523162842)
			r13 = (r10 * 0)
			r10 = (0.0 - r16)
			r16 = (r10 + r6)
			r10 = fma(r17, 1.2000000298023219, 1.559999942779541)
			r6 = (r7 < 0.0)
			r21 = (r6 and 1.0 or 0.0)
			r6 = fma(r17, 1.2000000298023219, 1.559999942779541)
			r22 = (r7 > 0.0)
			r7 = (r22 and 1.0 or 0.0)
			r22 = fma(r17, 1.2000000298023219, 1.559999942779541)
			r17 = (r9 < 0.0)
			r23 = (r17 and 1.0 or 0.0)
			r17 = (r3 + (-0.47999998927116394))
			r24 = (r9 > 0.0)
			r9 = (r24 and 1.0 or 0.0)
			r24 = (r12 * 0)
			r12 = (0.0 - r21)
			r21 = (r12 + r7)
			r12 = (r3 >= 0.20000000298023224)
			r7 = (r12 and 1.0 or 0.0)
			r12 = fma(0.17307698369555094, r17, 1.9099999666213989)
			r25 = (0.0 - r23)
			r23 = (r25 + r9)
			r9 = fma(0.17307698369555094, r17, 1.9099999666213989)
			r25 = fma(0.17307698369555094, r17, 1.9099999666213989)
			r17 = (r1 * (-0.036525840746621956))
			r26 = (r11 * 0)
			r11 = fma(r8, (-1.559999942779541), 1.559999942779541)
			r27 = (r21 * 1)
			r21 = fma(r8, (-1.559999942779541), 1.559999942779541)
			r28 = (0.0 - r7)
			r29 = fma(r8, r28, r8)
			r8 = fma(r13, 2.0, 0)
			r13 = exp2(r17)
			r17 = fma(r24, 2.0, 0)
			r24 = fma(r26, 2.0, 0)
			r26 = fma(r10, r29, r15)
			r15 = (r3 >= 0.47999998927116394)
			r10 = (r15 and 1.0 or 0.0)
			r15 = fma(r6, r29, r21)
			r21 = fma(r22, r29, r11)
			r11 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = (r23 * 1)
			r23 = A.ScaleAttr[2]
			r28 = fma(r13, (-40.000038147009036), 40.000038147009036)
			r13 = (0.0 - r10)
			r30 = fma(r7, r13, r7)
			r13 = (r16 * 1)
			r16 = A.ScaleAttr[4]
			r7 = fma(r18, r30, r26)
			r18 = fma(r19, r30, r15)
			r19 = A.ScaleAttr[3]
			r15 = (0.0 - r3)
			r26 = fma(r10, r15, r10)
			r10 = fma(r20, r30, r21)
			r21 = (r8 * r27)
			r20 = (r24 * r13)
			r30 = fma(r12, r26, r7)
			r12 = fma(r9, r26, r18)
			r18 = fma(r25, r26, r10)
			r10 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			r9 = fma(r21, (-2.0), r8)
			r8 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r15 = (r1 + D[2][4])
			r1 = (r17 * r6)
			r31 = (r13 * r29)
			r13 = (r6 * r22)
			r6 = (r27 * r11)
			r27 = fma(r20, (-2.0), r24)
			r20 = (r15 * r15)
			r24 = fma(r1, (-2.0), r17)
			r17 = fma(r31, (-2.0), r29)
			r31 = fma(r13, (-2.0), r22)
			r22 = fma(r3, 2, r12)
			r12 = fma(r6, (-2.0), r11)
			r11 = (r20 * 0)
			r20 = fma(r3, 2, r30)
			r30 = fma(r3, 2, r18)
			r18 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = (r11 * 0.5)
			r3 = (r5 * (-1))
			r5 = (r11 * 0.5)
			r6 = (r5 * 0)
			r5 = (r11 * 0.5)
			r11 = (r5 * 0)
			r5 = fma(r4, 1.0471975803375244, r17)
			r17 = fma(r2, 6.2831854820251465, r31)
			r2 = fma(r18, 1.0471975803375244, r12)
			r12 = (r22 * r23)
			r23 = (r30 * r19)
			r30 = fma(r15, r10, r11)
			r10 = fma(r27, r28, r5)
			r27 = fma(r24, r28, r17)
			r24 = fma(r9, r28, r2)
			r28 = (r14 * r20)
			K[7] = (r12 * D[3][3])
			K[32] = (r23 * D[3][4])
			r23 = fma(r15, r26, r3)
			r3 = fma(r30, r16, r8)
			K[30] = (r28 * D[3][2])
			r28 = sin(r10)
			r30 = cos(r10)
			r10 = fma(r15, r25, r6)
			r15 = cos(r27)
			r6 = fma(r23, r16, r21)
			r21 = cos(r24)
			r23 = (r3 * D[6][1])
			r25 = sin(r27)
			r27 = (r3 * D[5][1])
			r8 = sin(r24)
			r24 = (r3 * D[4][1])
			r3 = fma(r10, r16, r7)
			r10 = fma(r6, D[6][2], r23)
			r23 = fma(r6, D[5][2], r27)
			r27 = fma(r6, D[4][2], r24)
			K[28] = (0.0 - r28)
			K[26] = (r30 * r15)
			K[25] = (r30 * r21)
			r6 = (r21 * r25)
			r24 = (r21 * r15)
			r21 = (r8 * r25)
			r7 = (r8 * r15)
			K[22] = (r30 * r8)
			K[31] = (r30 * r25)
			r30 = fma(r3, D[4][3], r27)
			K[27] = fma(r28, r24, r21)
			r27 = (0.0 - r6)
			K[29] = fma(r28, r7, r27)
			r27 = (0.0 - r7)
			K[10] = fma(r28, r6, r27)
			K[8] = fma(r28, r21, r24)
			r28 = fma(r3, D[5][3], r23)
			K[11] = (r30 + D[4][4])
			r30 = fma(r3, D[6][3], r10)
			K[19] = (r28 + D[5][4])
			r28 = (K[11] * W[10][1])
			r3 = (K[11] * W[11][1])
			K[15] = (r30 + D[6][4])
			r30 = fma(K[19], W[10][2], r28)
			r28 = fma(K[19], W[11][2], r3)
			r3 = fma(K[15], W[10][3], r30)
			r30 = fma(K[15], W[11][3], r28)
			r28 = (r3 + W[10][4])
			r3 = (r30 + W[11][4])
			r30 = fma(0.0, r28, r3)
			r10 = (1.0 / r30)
			r30 = fma(0.0, r3, r28)
			r3 = (r30 * r10)
			r30 = (0.0 - W[18][2])
			r10 = fma(r3, W[18][4], r30)
			r30 = (1.0 / r10)
			r10 = (0.0 - W[18][3])
			r3 = fma(r30, r10, (-3))
			r30 = (r3 * 0.33333333333333331)
			r3 = clamp(r30, 0.0, 1.0)
			K[17] = (r3 <= 0.0)
			if (not K[17]) then
			else
				K[16] = (W[18][2] * 5.0)
			end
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-0.20000000298023224), r6)
			r6 = (K[7] * r5)
			r5 = (K[30] * r8)
			r8 = (r6 * K[28])
			r9 = (K[32] * r7)
			r7 = fma(r5, K[26], r8)
			r8 = (r6 * K[25])
			r10 = fma(K[31], r9, r7)
			r7 = (r6 * K[22])
			r11 = fma(r5, K[27], r8)
			r8 = (0.0 + r10)
			r10 = fma(r5, K[29], r7)
			r7 = fma(K[10], r9, r11)
			r11 = (0.0 * r6)
			r6 = (r8 * K[24])
			r12 = (0.0 + r7)
			r7 = fma(0.0, r5, r11)
			r5 = fma(K[8], r9, r10)
			r10 = (r8 * K[18])
			r11 = fma(r12, K[13], r6)
			r6 = fma(0.0, r9, r7)
			r9 = (0.0 + r5)
			r5 = (r8 * K[12])
			r8 = fma(r12, K[23], r10)
			r10 = (r6 + 1.0)
			r6 = fma(r9, K[9], r11)
			r11 = fma(r12, K[21], r5)
			r12 = fma(r9, K[20], r8)
			r8 = fma(K[11], r10, r6)
			r6 = fma(r9, K[14], r11)
			r9 = fma(K[19], r10, r12)
			r12 = (r8 * W[11][1])
			r11 = (r8 * W[10][1])
			r5 = (r8 * W[9][1])
			r7 = (r8 * W[8][1])
			r8 = fma(K[15], r10, r6)
			r6 = fma(r9, W[11][2], r12)
			r12 = fma(r9, W[10][2], r11)
			r11 = fma(r9, W[9][2], r5)
			r5 = fma(r9, W[8][2], r7)
			r7 = fma(r8, W[11][3], r6)
			r6 = fma(r8, W[10][3], r12)
			r12 = fma(r8, W[9][3], r11)
			r11 = fma(r8, W[8][3], r5)
			r8 = (r7 + W[11][4])
			r7 = (r6 + W[10][4])
			r6 = (r12 + W[9][4])
			r12 = (r11 + W[8][4])
			r3 = r12
			r2 = r6
			r1 = r7
			r4 = r8
			if (not K[17]) then
			else
				r1 = K[16]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

