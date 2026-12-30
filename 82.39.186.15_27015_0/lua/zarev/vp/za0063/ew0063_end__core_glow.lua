-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_end__core_glow.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			r10 = mn(0.0, r4)
			if r11 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r11) then
				r12 = 0
			end
			K[29] = r12
			if r6 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			if (not r6) then
				r7 = 0
			end
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r10 + r9)
			if r11 then
				r10 = (r12 * D[8][1])
				K[31] = r10
			else
				K[31] = 0
			end
			if r11 then
				r10 = (r12 * D[9][1])
				K[8] = r10
			else
				K[8] = 0
			end
			if r6 then
				r10 = (r7 * D[8][2])
				K[25] = r10
			else
				K[25] = 0
			end
			if r6 then
				r10 = (r7 * D[9][2])
				K[28] = r10
			else
				K[28] = 0
			end
			if r2 then
				r10 = (r5 * D[8][3])
				r9 = r10
			else
				r9 = 0
			end
			K[22] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[29] = r11
			end
			if r6 then
				r6 = (r7 * D[10][2])
				K[11] = r6
			end
			if r2 then
				r6 = (r5 * D[10][3])
				K[9] = r6
			end
			if (not r2) then
				K[22] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r6)
			r11 = (r4 + r6)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r9 = floor(r11)
			r11 = (r9 < 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r9 > 0.0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.20000000298023224))
			r13 = (r2 * 2.0)
			r14 = floor(r13)
			r13 = (r3 + (-0.50999999046325684))
			r15 = fma((-0.19354840260266576), r11, 1.0099999904632568)
			r16 = fma(0, r11, 1.0099999904632568)
			r17 = fma((-0.19354840260266576), r11, 1.0099999904632568)
			r11 = (r3 + (-0.87999999523162842))
			r18 = (0.0 - r10)
			r10 = (r18 + r9)
			r18 = (r6 * 2.0)
			r9 = floor(r18)
			r18 = fma(r11, (-1.8333332505491078), 0.62999999523162842)
			r19 = fma(r11, 0, 1.0099999904632568)
			r20 = fma(r11, (-1.8333332505491078), 0.62999999523162842)
			r11 = fma((-0.5454544961945148), r13, 0.94999998807907104)
			r21 = fma(0, r13, 1.0099999904632568)
			r22 = fma((-0.5454544961945148), r13, 0.94999998807907104)
			r13 = (r3 + 0)
			r23 = (r14 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r14 > 0.0)
			r14 = (r23 and 1.0 or 0.0)
			r23 = (r12 * 0)
			r12 = (r3 + (-0.73000001907348633))
			r25 = fma(r13, 0, 1.0099999904632568)
			r26 = fma(r13, 0, 1.0099999904632568)
			r27 = fma(r13, 0, 1.0099999904632568)
			r13 = (0.0 - r24)
			r24 = (r13 + r14)
			r14 = (r3 >= 0)
			r13 = (r14 and 1.0 or 0.0)
			r14 = (r3 >= 0.20000000298023224)
			r28 = (r14 and 1.0 or 0.0)
			r14 = fma((-1.3333334657881204), r12, 0.82999998331069946)
			r29 = fma(0, r12, 1.0099999904632568)
			r30 = fma((-1.3333334657881204), r12, 0.82999998331069946)
			r12 = (r9 < 0.0)
			r31 = (r12 and 1.0 or 0.0)
			r12 = (r9 > 0.0)
			r9 = (r12 and 1.0 or 0.0)
			r12 = fma(r13, (-1.0099999904632568), 1.0099999904632568)
			r32 = fma(r13, (-1.0099999904632568), 1.0099999904632568)
			r33 = fma(r13, (-1.0099999904632568), 1.0099999904632568)
			r34 = (r5 * 0)
			r5 = (0.0 - r28)
			r35 = fma(r13, r5, r13)
			r5 = (r7 * 0)
			r7 = (0.0 - r31)
			r31 = (r7 + r9)
			r7 = fma(r23, 2.0, 0)
			r23 = fma(r34, 2.0, 0)
			r34 = fma(r5, 2.0, 0)
			r5 = fma(r25, r35, r12)
			r12 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r13 = (r3 >= 0.50999999046325684)
			r36 = (r13 and 1.0 or 0.0)
			r13 = fma(r26, r35, r32)
			r32 = (r3 >= 0.73000001907348633)
			r26 = (r32 and 1.0 or 0.0)
			r32 = fma(r27, r35, r33)
			r35 = (r24 * 0)
			r24 = (r31 * 0)
			r31 = (0.0 - r36)
			r33 = fma(r28, r31, r28)
			r28 = (r10 * 0)
			r10 = (0.0 - r26)
			r31 = fma(r36, r10, r36)
			r10 = fma(r16, r33, r13)
			r16 = fma(r17, r33, r32)
			r32 = (r7 * r35)
			r17 = (r23 * r24)
			r13 = fma(r15, r33, r5)
			r33 = fma(r21, r31, r10)
			r21 = A.ScaleAttr[4]
			r10 = fma(r22, r31, r16)
			r22 = (r3 >= 0.87999999523162842)
			r16 = (r22 and 1.0 or 0.0)
			r22 = fma(r32, (-2.0), r7)
			r7 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r5 = A.LocalVecAttr[3]
			r15 = fma(r17, (-2.0), r23)
			r23 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r36 = A.LocalPosAttr[3]
			r27 = (r1 + D[2][4])
			r37 = (r24 * r25)
			r24 = (0.0 - r16)
			r38 = fma(r26, r24, r26)
			r24 = fma(r11, r31, r13)
			r31 = (r34 * r28)
			r11 = (r35 * r12)
			r35 = (r3 >= 1)
			r3 = (r35 and 1.0 or 0.0)
			r35 = fma(r29, r38, r33)
			r29 = (r28 * r9)
			r28 = fma(r31, (-2.0), r34)
			r31 = fma(r11, (-2.0), r12)
			r11 = fma(r14, r38, r24)
			r24 = fma(r30, r38, r10)
			r38 = (0.0 - r3)
			r30 = fma(r16, r38, r16)
			r16 = fma(r37, (-2.0), r25)
			r37 = fma(r29, (-2.0), r9)
			r29 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r6 + (-0.5))
			r6 = ((-1/0) * r27)
			r9 = exp2(r6)
			r6 = fma((-0), r9, 0)
			r9 = (0.0 - r6)
			r6 = (r9 + r27)
			r9 = (r6 * 1)
			r6 = (r9 * 0)
			r9 = (r6 * 0)
			r25 = (r6 * (-1))
			r38 = (r6 * 0)
			r6 = ((-1/0) * r27)
			r27 = exp2(r6)
			r6 = fma(r27, (-1), 1)
			r27 = fma(r29, 0, r31)
			r31 = A.ScaleAttr[2]
			r29 = fma(r4, 0, r16)
			r4 = A.ScaleAttr[3]
			r16 = fma(r2, 0, r37)
			r2 = fma(r6, r7, r9)
			r9 = fma(r19, r30, r35)
			r19 = fma(r22, r1, r27)
			r27 = fma(r18, r30, r11)
			r18 = fma(r15, r1, r29)
			r29 = fma(r28, r1, r16)
			r28 = fma(r20, r30, r24)
			r20 = fma(r6, r32, r25)
			r32 = fma(r6, r5, r38)
			r6 = fma(r2, r21, r23)
			r23 = fma(r3, 1.0099999904632568, r9)
			r9 = fma(r3, 0.40999999642372131, r27)
			r27 = fma(r3, 0.40999999642372131, r28)
			r3 = sin(r18)
			r28 = cos(r18)
			r18 = (r6 * D[6][1])
			r2 = cos(r29)
			r38 = (r6 * D[4][1])
			r5 = cos(r19)
			r25 = (r6 * D[5][1])
			r6 = sin(r19)
			r19 = (r23 * r31)
			r31 = sin(r29)
			r29 = fma(r20, r21, r17)
			r17 = (r8 * r9)
			r9 = (r27 * r4)
			r4 = fma(r32, r21, r36)
			K[32] = (r19 * D[3][3])
			r19 = fma(r29, D[6][2], r18)
			r18 = fma(r29, D[4][2], r38)
			r38 = fma(r29, D[5][2], r25)
			K[7] = (r17 * D[3][2])
			r17 = (r3 * r5)
			r29 = (r6 * r28)
			K[10] = (r2 * r6)
			r25 = (r5 * r28)
			K[30] = (r3 * r2)
			r21 = (r3 * r6)
			r6 = fma(r4, D[6][3], r19)
			r19 = fma(r4, D[4][3], r18)
			r18 = fma(r4, D[5][3], r38)
			K[14] = (r2 * r5)
			K[15] = (r2 * r28)
			K[13] = (r9 * D[3][4])
			r9 = (0.0 - r17)
			K[18] = fma(r31, r29, r9)
			r9 = (0.0 - r29)
			K[16] = fma(r31, r17, r9)
			K[19] = fma(r31, r25, r21)
			K[20] = fma(r31, r21, r25)
			K[24] = (0.0 - r31)
			K[27] = (r19 + D[4][4])
			K[26] = (r18 + D[5][4])
			r18 = (K[27] * W[10][1])
			r19 = (K[27] * W[11][1])
			r31 = fma(K[26], W[10][2], r18)
			K[17] = (r6 + D[6][4])
			r6 = fma(K[26], W[11][2], r19)
			r19 = fma(K[17], W[10][3], r31)
			r31 = fma(K[17], W[11][3], r6)
			r6 = (r19 + W[10][4])
			r19 = (r31 + W[11][4])
			r31 = fma(0.0, r19, r6)
			r18 = fma(0.0, r6, r19)
			r19 = (1.0 / r18)
			r18 = (r31 * 0.20000000298023224)
			r6 = (0.0 - r19)
			r25 = fma(r18, r6, 0.20000000298023224)
			r6 = (0.0 - r25)
			r25 = (r31 + r6)
			r6 = (r19 * r25)
			r19 = (0.0 - W[18][2])
			r25 = fma(r6, W[18][4], r19)
			r19 = (1.0 / r25)
			r25 = (0.0 - W[18][3])
			r6 = fma(r19, r25, 0)
			r19 = (r6 * 0.33333333333333331)
			r6 = clamp(r19, 0.0, 1.0)
			K[21] = (r6 <= 0.0)
			if (not K[21]) then
			else
				K[23] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[32] * r5)
			r5 = (K[7] * r8)
			r8 = (r6 * K[24])
			r9 = (K[13] * r7)
			r7 = (r6 * K[14])
			r10 = (r6 * K[10])
			r11 = fma(r5, K[15], r8)
			r8 = (0.0 * r6)
			r6 = fma(r5, K[19], r7)
			r7 = fma(r5, K[18], r10)
			r10 = fma(K[30], r9, r11)
			r11 = fma(0.0, r5, r8)
			r8 = fma(K[16], r9, r6)
			r6 = fma(K[20], r9, r7)
			r7 = (0.0 + r10)
			r10 = fma(0.0, r9, r11)
			r9 = (0.0 + r8)
			r8 = (r7 * K[31])
			r11 = (0.0 + r6)
			r6 = (r7 * K[8])
			r5 = fma(r9, K[25], r8)
			r8 = (r10 + 1.0)
			r10 = (r7 * K[29])
			r7 = fma(r9, K[28], r6)
			r6 = fma(r11, K[22], r5)
			r5 = fma(r9, K[11], r10)
			r9 = fma(r11, K[12], r7)
			r7 = fma(K[27], r8, r6)
			r6 = fma(r11, K[9], r5)
			r5 = fma(K[26], r8, r9)
			r9 = (r7 * W[0][1])
			r11 = (r7 * W[1][1])
			r10 = (r7 * W[2][1])
			r12 = fma(K[17], r8, r6)
			r6 = fma(r5, W[0][2], r9)
			r9 = fma(r5, W[1][2], r11)
			r11 = fma(r5, W[2][2], r10)
			r10 = fma(r12, W[0][3], r6)
			r6 = fma(r12, W[1][3], r9)
			r9 = fma(r12, W[2][3], r11)
			r11 = (r7 * W[3][1])
			r8 = (r10 + W[0][4])
			r10 = (r6 + W[1][4])
			r6 = (r9 + W[2][4])
			r9 = fma(r5, W[3][2], r11)
			r11 = (r8 * W[7][1])
			r13 = (r8 * W[6][1])
			r8 = (r6 + 0.20000000298023224)
			r6 = fma(r10, W[7][2], r11)
			r11 = fma(r12, W[3][3], r9)
			r9 = fma(r10, W[6][2], r13)
			r10 = (r7 * W[9][1])
			r13 = fma(r8, W[7][3], r6)
			r6 = (r11 + W[3][4])
			r11 = fma(r8, W[6][3], r9)
			r9 = (r7 * W[11][1])
			r8 = (r7 * W[8][1])
			r7 = fma(r6, W[7][4], r13)
			r13 = fma(r5, W[9][2], r10)
			r10 = (1.0 / r7)
			r7 = fma(r5, W[11][2], r9)
			r9 = fma(r6, W[6][4], r11)
			r11 = fma(r5, W[8][2], r8)
			r8 = fma(r12, W[11][3], r7)
			r7 = fma(r12, W[9][3], r13)
			r13 = fma(r12, W[8][3], r11)
			r11 = (r9 * r10)
			r9 = (r8 + W[11][4])
			r3 = r9
			r8 = (r7 + W[9][4])
			r7 = (r13 + W[8][4])
			r4 = r8
			r8 = (r11 * r9)
			r2 = r7
			r1 = r8
			if (not K[21]) then
			else
				r1 = K[23]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

