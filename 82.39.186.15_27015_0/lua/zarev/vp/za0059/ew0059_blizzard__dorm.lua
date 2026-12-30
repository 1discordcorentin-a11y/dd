-- oink.industries
-- lua source: lua/zarev/vp/za0059/ew0059_blizzard__dorm.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[22] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[31] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r13 * D[8][1])
				K[24] = r10
			else
				K[24] = 0
			end
			if r11 then
				r10 = (r13 * D[9][1])
				K[11] = r10
			else
				K[11] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[32] = r14
			if r12 then
				r14 = (r2 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r8 + r7)
			K[16] = r10
			if r11 then
				r11 = (r13 * D[10][1])
				K[22] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[31] = r11
			end
			if (not r12) then
				K[16] = 0
			end
			if (not r12) then
				K[32] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[26] = r6
			if (not r9) then
				r5 = 0
			end
			K[23] = r5
			if r9 then
				r5 = (r6 * D[8][3])
				K[23] = r5
			end
			if r9 then
				r5 = (r6 * D[9][3])
				K[7] = r5
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[26] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r5 = (r4 + r9)
			r12 = (r9 + r6)
			r11 = (r4 + r6)
			r2 = fma(r5, 0.5, (-0.5))
			r5 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r13 = floor(r11)
			r11 = (r9 * 2.0)
			r10 = floor(r11)
			r11 = (r6 * 2.0)
			r8 = floor(r11)
			r11 = (r13 < 0.0)
			r7 = (r11 and 1.0 or 0.0)
			r11 = (r13 > 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r7)
			r7 = (r11 + r13)
			r13 = (r3 + (-0.44999998807907104))
			r11 = (r3 + (-0.20000000298023224))
			r15 = (r10 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r3 + 0)
			r17 = (r10 > 0.0)
			r10 = (r17 and 1.0 or 0.0)
			r17 = (r2 * 0)
			r2 = (r8 < 0.0)
			r18 = (r2 and 1.0 or 0.0)
			r2 = fma(0.63999990463256262, r11, 0.72000002861022949)
			r19 = (r8 > 0.0)
			r8 = (r19 and 1.0 or 0.0)
			r19 = fma(r13, 0.21818182212262108, 0.87999999523162842)
			r20 = fma(0.63999990463256262, r11, 0.72000002861022949)
			r21 = fma(0.63999990463256262, r11, 0.72000002861022949)
			r11 = fma(r15, 0.90000002235174137, 0.54000002145767212)
			r22 = (0.0 - r18)
			r18 = (r22 + r8)
			r22 = fma(r15, 0.90000002235174137, 0.54000002145767212)
			r8 = fma(r15, 0.90000002235174137, 0.54000002145767212)
			r15 = fma(r13, 0.21818182212262108, 0.87999999523162842)
			r23 = fma(r13, 0.21818182212262108, 0.87999999523162842)
			r13 = (r5 * 0)
			r5 = (r3 >= 0)
			r24 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r16)
			r16 = (r5 + r10)
			r10 = (r3 >= 0.20000000298023224)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r1 * (-0.029146317580716615))
			r25 = fma(r17, 2.0, 0)
			r17 = (r12 * 0.034906584769487381)
			r12 = fma(r13, 2.0, 0)
			r13 = fma(r24, (-0.54000002145767212), 0.54000002145767212)
			r26 = fma(r24, (-0.54000002145767212), 0.54000002145767212)
			r27 = fma(r24, (-0.54000002145767212), 0.54000002145767212)
			r28 = exp2(r10)
			r10 = (0.0 - r5)
			r29 = fma(r24, r10, r24)
			r10 = fma(r17, 2.0, (-0.087266460061073303))
			r17 = (r3 >= 0.44999998807907104)
			r24 = (r17 and 1.0 or 0.0)
			r17 = (r16 * 0)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = fma(r11, r29, r13)
			r13 = fma(r22, r29, r26)
			r22 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r11 = A.InitRotateAttr[3]
			r30 = fma(r8, r29, r27)
			r8 = (0.0 - r24)
			r29 = fma(r5, r8, r5)
			r5 = (r18 * 0)
			r18 = fma(r28, (-50.000047683761295), 50.000047683761295)
			r28 = (0.0 - r3)
			r8 = fma(r24, r28, r24)
			r28 = (r7 * 0)
			r7 = fma(r2, r29, r16)
			r2 = A.ScaleAttr[2]
			r16 = fma(r20, r29, r13)
			r13 = A.ScaleAttr[3]
			r20 = fma(r21, r29, r30)
			r30 = fma(r19, r8, r7)
			r19 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r29 = (r1 + D[2][4])
			r1 = (r25 * r17)
			r24 = fma(r15, r8, r16)
			r15 = fma(r23, r8, r20)
			r8 = (r12 * r5)
			r20 = (r10 * r28)
			r23 = (r29 * r29)
			r16 = fma(r1, (-2.0), r25)
			r1 = (r17 * r22)
			r17 = (r5 * r26)
			r5 = (r28 * r11)
			r28 = fma(r8, (-2.0), r12)
			r8 = (r23 * 0)
			r23 = fma(r20, (-2.0), r10)
			r10 = fma(r1, (-2.0), r22)
			r22 = fma(r17, (-2.0), r26)
			r17 = fma(r5, (-2.0), r11)
			r5 = (r8 * 0.5)
			r11 = (r5 * 0)
			r5 = (r8 * 0.5)
			r26 = (r5 * 1)
			r5 = (r8 * 0.5)
			r8 = (r5 * 0)
			r5 = fma(r3, 1, r30)
			r30 = A.ScaleAttr[4]
			r1 = fma(r3, 1, r24)
			r24 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r25 = fma(r3, 1, r15)
			r3 = (r26 * K[11])
			r15 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r26 * K[16])
			r27 = (r26 * K[7])
			r26 = (r9 + (-0.5))
			r9 = fma(r11, K[24], r3)
			r3 = fma(r15, 0, r10)
			r10 = fma(r4, 6.2831854820251465, r17)
			r17 = fma(r11, K[32], r6)
			r6 = fma(r11, K[23], r27)
			r27 = fma(r26, 0, r22)
			r26 = fma(r8, K[22], r9)
			r9 = fma(r16, r18, r3)
			r16 = fma(r23, r18, r10)
			r10 = fma(r8, K[31], r17)
			r17 = fma(r8, K[26], r6)
			r6 = fma(r28, r18, r27)
			r18 = (r1 * r2)
			r1 = fma(r29, r19, r26)
			r19 = (r14 * r5)
			r14 = fma(r29, r7, r10)
			r7 = fma(r29, r21, r17)
			r21 = (r25 * r13)
			K[12] = (r18 * D[3][3])
			K[8] = (r19 * D[3][2])
			r19 = sin(r9)
			r18 = cos(r16)
			r13 = fma(r14, r30, r20)
			r20 = cos(r9)
			r9 = fma(r7, r30, r12)
			r12 = cos(r6)
			K[18] = (r21 * D[3][4])
			r21 = sin(r6)
			r6 = fma(r1, r30, r24)
			K[25] = sin(r16)
			r16 = (r6 * D[6][1])
			r1 = (r6 * D[4][1])
			r24 = (r6 * D[5][1])
			K[21] = (r18 * r19)
			r6 = (r19 * r12)
			r30 = (r19 * r21)
			r19 = (r20 * r12)
			K[28] = (r18 * r12)
			r12 = (r20 * r21)
			K[30] = (r18 * r20)
			r20 = (r18 * r21)
			r21 = fma(r13, D[6][2], r16)
			r16 = fma(r13, D[4][2], r1)
			r1 = fma(r13, D[5][2], r24)
			r24 = (0.0 - r12)
			K[10] = fma(K[25], r6, r24)
			r24 = (0.0 - r6)
			r6 = fma(K[25], r12, r24)
			K[13] = fma(K[25], r19, r30)
			r12 = fma(K[25], r30, r19)
			K[29] = (0.0 - r20)
			K[27] = (0.0 - r6)
			r6 = fma(r9, D[6][3], r21)
			K[9] = (0.0 - r12)
			r12 = fma(r9, D[5][3], r1)
			r1 = fma(r9, D[4][3], r16)
			K[19] = (r1 + D[4][4])
			K[20] = (r12 + D[5][4])
			K[14] = (r6 + D[6][4])
			r6 = (K[19] * W[11][1])
			r12 = (K[19] * W[10][1])
			r1 = fma(K[20], W[11][2], r6)
			r6 = fma(K[20], W[10][2], r12)
			r12 = fma(K[14], W[11][3], r1)
			r1 = fma(K[14], W[10][3], r6)
			r6 = (r12 + W[11][4])
			r12 = (r1 + W[10][4])
			r1 = fma(0.0, r12, r6)
			r9 = fma(0.0, r6, r12)
			r12 = (1.0 / r1)
			r1 = (r9 * 0)
			r6 = (0.0 - r12)
			r16 = fma(r1, r6, 0)
			r6 = (0.0 - r16)
			r16 = (r9 + r6)
			r9 = (r12 * r16)
			r12 = (0.0 - W[18][2])
			r16 = fma(r9, W[18][4], r12)
			r12 = (1.0 / r16)
			r16 = (0.0 - W[18][3])
			r9 = fma(r12, r16, (-4))
			r12 = (r9 * 0.5)
			r9 = clamp(r12, 0.0, 1.0)
			K[15] = (r9 <= 0.0)
			if (not K[15]) then
			else
				K[17] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r6 = (K[8] * r8)
			r8 = (K[12] * r5)
			r5 = (K[18] * r7)
			r7 = (0.0 - r5)
			r9 = (K[25] * r7)
			r7 = (r5 * K[30])
			r10 = fma(r6, K[28], r9)
			r9 = (0.0 * r5)
			r11 = (r5 * K[21])
			r5 = fma(r6, K[13], r7)
			r7 = fma(r8, K[29], r10)
			r10 = fma(r6, K[10], r11)
			r11 = fma(r8, K[27], r5)
			r5 = (0.0 + r7)
			r7 = fma(0.0, r6, r9)
			r6 = fma(r8, K[9], r10)
			r10 = (0.0 + r11)
			r11 = (r5 * K[24])
			r9 = (0.0 - r8)
			r8 = fma(0.0, r9, r7)
			r7 = (r5 * K[11])
			r9 = (r5 * K[22])
			r5 = (0.0 + r6)
			r6 = fma(r10, K[32], r11)
			r11 = fma(r10, K[16], r7)
			r7 = (r8 + 1.0)
			r8 = fma(r5, K[23], r6)
			r6 = fma(r10, K[31], r9)
			r9 = fma(r5, K[7], r11)
			r11 = fma(K[19], r7, r8)
			r8 = fma(r5, K[26], r6)
			r6 = fma(K[20], r7, r9)
			r9 = (r11 * W[0][1])
			r5 = fma(K[14], r7, r8)
			r8 = (r11 * W[1][1])
			r7 = (r11 * W[2][1])
			r10 = fma(r6, W[0][2], r9)
			r9 = fma(r6, W[1][2], r8)
			r8 = fma(r6, W[2][2], r7)
			r7 = fma(r5, W[0][3], r10)
			r10 = (r11 * W[3][1])
			r12 = fma(r5, W[1][3], r9)
			r9 = fma(r5, W[2][3], r8)
			r8 = (r7 + W[0][4])
			r7 = fma(r6, W[3][2], r10)
			r10 = (r12 + W[1][4])
			r12 = (r9 + W[2][4])
			r9 = (r8 * W[7][1])
			r13 = fma(r5, W[3][3], r7)
			r7 = (r12 + 0)
			r12 = fma(r10, W[7][2], r9)
			r9 = (r8 * W[6][1])
			r8 = (r11 * W[9][1])
			r14 = (r13 + W[3][4])
			r13 = fma(r7, W[7][3], r12)
			r12 = (r11 * W[8][1])
			r15 = fma(r10, W[6][2], r9)
			r10 = fma(r6, W[9][2], r8)
			r8 = (r11 * W[11][1])
			r11 = fma(r14, W[7][4], r13)
			r13 = fma(r7, W[6][3], r15)
			r15 = (1.0 / r11)
			r11 = fma(r6, W[8][2], r12)
			r12 = fma(r5, W[9][3], r10)
			r10 = fma(r6, W[11][2], r8)
			r8 = fma(r14, W[6][4], r13)
			r13 = fma(r5, W[8][3], r11)
			r11 = (r12 + W[9][4])
			r12 = fma(r5, W[11][3], r10)
			r10 = (r8 * r15)
			r8 = (r13 + W[8][4])
			r13 = (r12 + W[11][4])
			r12 = (r10 * r13)
			r4 = r8
			r2 = r11
			r1 = r12
			r3 = r13
			if (not K[15]) then
			else
				r1 = K[17]
				r4 = 0
				r2 = 0
			end
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

