-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_end__core_glow.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			K[23] = r7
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
				K[28] = r10
			else
				K[28] = 0
			end
			if r6 then
				r10 = (r7 * D[8][2])
				K[25] = r10
			else
				K[25] = 0
			end
			if r6 then
				r10 = (r7 * D[9][2])
				K[7] = r10
			else
				K[7] = 0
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
				K[16] = r9
			else
				K[16] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[29] = r11
			end
			if r6 then
				r6 = (r7 * D[10][2])
				K[23] = r6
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
			r5 = (r3 + (-0.50999999046325684))
			r7 = (r3 + 0)
			r11 = (r3 >= 0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r4 + r2)
			r9 = (r2 + r6)
			r10 = (r4 + r6)
			r13 = fma(r11, 0.5, (-0.5))
			r11 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r14 = floor(r10)
			r10 = (r14 < 0.0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = (r14 > 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r15)
			r15 = (r10 + r14)
			r14 = (r6 * 2.0)
			r10 = floor(r14)
			r14 = (r2 * 2.0)
			r16 = fma((-0.5454544961945148), r5, 0.94999998807907104)
			r17 = floor(r14)
			r14 = fma(0, r5, 1.0099999904632568)
			r18 = (r3 + (-0.20000000298023224))
			r19 = fma((-0.5454544961945148), r5, 0.94999998807907104)
			r5 = fma((-0.19354840260266576), r18, 1.0099999904632568)
			r20 = fma(0, r18, 1.0099999904632568)
			r21 = fma((-0.19354840260266576), r18, 1.0099999904632568)
			r18 = (r10 < 0.0)
			r22 = (r18 and 1.0 or 0.0)
			r18 = (r10 > 0.0)
			r10 = (r18 and 1.0 or 0.0)
			r18 = fma(r7, 0, 1.0099999904632568)
			r23 = fma(r7, 0, 1.0099999904632568)
			r24 = fma(r7, 0, 1.0099999904632568)
			r7 = (r3 + (-0.87999999523162842))
			r25 = (0.0 - r22)
			r22 = (r25 + r10)
			r10 = (r17 < 0.0)
			r25 = (r10 and 1.0 or 0.0)
			r10 = (r17 > 0.0)
			r17 = (r10 and 1.0 or 0.0)
			r10 = fma(r7, (-1.8333332505491078), 0.62999999523162842)
			r26 = (r3 >= 0.20000000298023224)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r7, 0, 1.0099999904632568)
			r28 = fma(r7, (-1.8333332505491078), 0.62999999523162842)
			r7 = (0.0 - r25)
			r25 = (r7 + r17)
			r7 = fma(r12, (-1.0099999904632568), 1.0099999904632568)
			r17 = (r13 * 0)
			r13 = fma(r12, (-1.0099999904632568), 1.0099999904632568)
			r29 = fma(r12, (-1.0099999904632568), 1.0099999904632568)
			r30 = (0.0 - r27)
			r31 = fma(r12, r30, r12)
			r12 = (r3 >= 0.50999999046325684)
			r30 = (r12 and 1.0 or 0.0)
			r12 = (r11 * 0)
			r11 = (r9 * 0)
			r9 = fma(r23, r31, r13)
			r13 = (0.0 - r30)
			r23 = fma(r27, r13, r27)
			r27 = A.InitRotateAttr[1]
			r13 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = fma(r17, 2.0, 0)
			r17 = fma(r12, 2.0, 0)
			r12 = fma(r18, r31, r7)
			r7 = fma(r11, 2.0, 0)
			r11 = fma(r24, r31, r29)
			r31 = (r3 >= 0.73000001907348633)
			r29 = (r31 and 1.0 or 0.0)
			r31 = fma(r20, r23, r9)
			r9 = (r25 * 0)
			r25 = A.ScaleAttr[4]
			r20 = fma(r5, r23, r12)
			r5 = (r15 * 0)
			r15 = fma(r21, r23, r11)
			r23 = (0.0 - r29)
			r21 = fma(r30, r23, r30)
			r30 = (r22 * 0)
			r22 = (r33 * r9)
			r23 = fma(r16, r21, r20)
			r16 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r12 = (r7 * r5)
			r24 = (r3 + (-0.73000001907348633))
			r18 = (r17 * r30)
			r34 = fma(r22, (-2.0), r33)
			r33 = (r9 * r27)
			r9 = (r30 * r13)
			r30 = fma(r12, (-2.0), r7)
			r12 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r35 = (r1 + D[2][4])
			r36 = fma(r18, (-2.0), r17)
			r18 = (r5 * r32)
			r5 = (r3 >= 0.87999999523162842)
			r17 = (r5 and 1.0 or 0.0)
			r5 = fma(r9, (-2.0), r13)
			r13 = fma((-1.3333334657881204), r24, 0.82999998331069946)
			r9 = fma(0, r24, 1.0099999904632568)
			r37 = fma(r18, (-2.0), r32)
			r32 = fma((-1.3333334657881204), r24, 0.82999998331069946)
			r24 = fma(r14, r21, r31)
			r14 = fma(r19, r21, r15)
			r19 = (0.0 - r17)
			r21 = fma(r29, r19, r29)
			r29 = fma(r33, (-2.0), r27)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = fma(r13, r21, r23)
			r23 = fma(r9, r21, r24)
			r9 = fma(r32, r21, r14)
			r21 = (r4 + (-0.5))
			r4 = (0.0 - r3)
			r32 = fma(r17, r4, r17)
			r17 = (r2 + (-0.5))
			r2 = (r6 + (-0.5))
			r6 = (r35 * (-1/0))
			r4 = exp2(r6)
			r6 = fma((-0), r4, 0)
			r4 = (0.0 - r6)
			r6 = (r35 + r4)
			r4 = (r6 * 1)
			r6 = (r4 * 0)
			r4 = (r6 * 0)
			r14 = (r6 * (-1))
			r24 = (r6 * 0)
			r6 = (r35 * (-1/0))
			r35 = exp2(r6)
			r6 = fma(r35, (-1), 1)
			r35 = fma(r21, 0, r29)
			r29 = A.ScaleAttr[2]
			r21 = fma(r6, r12, r4)
			r12 = A.ScaleAttr[3]
			r4 = fma(r17, 0, r5)
			r17 = fma(r2, 0, r37)
			r37 = fma(r34, r1, r35)
			r34 = fma(r10, r32, r27)
			r10 = fma(r26, r32, r23)
			r26 = fma(r28, r32, r9)
			r32 = fma(r36, r1, r4)
			r36 = fma(r30, r1, r17)
			r30 = fma(r6, r7, r14)
			r7 = fma(r21, r25, r16)
			r21 = fma(r3, 0.40999999642372131, r34)
			r34 = fma(r3, 1.0099999904632568, r10)
			r10 = sin(r37)
			r16 = fma(r3, 0.40999999642372131, r26)
			r26 = cos(r37)
			r37 = cos(r36)
			r3 = fma(r6, r22, r24)
			r22 = cos(r32)
			r6 = fma(r30, r25, r20)
			r30 = sin(r32)
			r32 = (r7 * D[6][1])
			r20 = (r34 * r29)
			r29 = sin(r36)
			r36 = (r7 * D[4][1])
			r34 = (r7 * D[5][1])
			r7 = (r16 * r12)
			r12 = (r8 * r21)
			r8 = fma(r6, D[6][2], r32)
			K[30] = (r20 * D[3][3])
			r20 = fma(r6, D[4][2], r36)
			r36 = fma(r6, D[5][2], r34)
			K[8] = (r37 * r26)
			r6 = (r10 * r22)
			K[32] = (r37 * r22)
			r34 = (r26 * r22)
			K[10] = (r37 * r10)
			r22 = fma(r3, r25, r11)
			r3 = (r26 * r30)
			r26 = (r10 * r30)
			K[12] = (r37 * r30)
			K[13] = (r7 * D[3][4])
			K[11] = (r12 * D[3][2])
			r12 = fma(r22, D[6][3], r8)
			r8 = fma(r22, D[4][3], r20)
			r20 = fma(r22, D[5][3], r36)
			K[14] = fma(r29, r34, r26)
			K[17] = (0.0 - r29)
			K[15] = fma(r29, r26, r34)
			r34 = (0.0 - r3)
			K[21] = fma(r29, r6, r34)
			r34 = (0.0 - r6)
			K[19] = fma(r29, r3, r34)
			K[24] = (r8 + D[4][4])
			K[20] = (r12 + D[6][4])
			K[27] = (r20 + D[5][4])
			r20 = (K[24] * W[11][1])
			r12 = (K[24] * W[10][1])
			r8 = fma(K[27], W[11][2], r20)
			r20 = fma(K[27], W[10][2], r12)
			r12 = fma(K[20], W[11][3], r8)
			r8 = fma(K[20], W[10][3], r20)
			r20 = (r12 + W[11][4])
			r12 = (r8 + W[10][4])
			r8 = fma(0.0, r12, r20)
			r29 = (1.0 / r8)
			r8 = fma(0.0, r20, r12)
			r20 = (r8 * 0.20000000298023224)
			r12 = (0.0 - r29)
			r34 = fma(r20, r12, 0.20000000298023224)
			r12 = (0.0 - r34)
			r34 = (r8 + r12)
			r12 = (r29 * r34)
			r29 = (0.0 - W[18][2])
			r34 = fma(r12, W[18][4], r29)
			r29 = (1.0 / r34)
			r34 = (0.0 - W[18][3])
			r12 = fma(r29, r34, 0)
			r29 = (r12 * 0.10000000000000001)
			r12 = clamp(r29, 0.0, 1.0)
			K[18] = (r12 <= 0.0)
			if (not K[18]) then
			else
				K[26] = (W[18][2] * 5.0)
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
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[30] * r5)
			r5 = (K[11] * r8)
			r8 = (r6 * K[17])
			r9 = (K[13] * r7)
			r7 = (r6 * K[8])
			r10 = fma(r5, K[32], r8)
			r8 = (r6 * K[10])
			r11 = fma(r5, K[14], r7)
			r7 = fma(K[12], r9, r10)
			r10 = (0.0 * r6)
			r6 = fma(r5, K[21], r8)
			r8 = fma(K[19], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r5 = fma(K[15], r9, r6)
			r6 = (0.0 + r8)
			r8 = (r11 * K[31])
			r10 = (r11 * K[28])
			r12 = (r11 * K[29])
			r11 = fma(0.0, r9, r7)
			r7 = (0.0 + r5)
			r5 = fma(r6, K[25], r8)
			r8 = fma(r6, K[7], r10)
			r10 = (r11 + 1.0)
			r11 = fma(r6, K[23], r12)
			r12 = fma(r7, K[22], r5)
			r5 = fma(r7, K[16], r8)
			r8 = fma(r7, K[9], r11)
			r7 = fma(K[24], r10, r12)
			r12 = fma(K[27], r10, r5)
			r5 = (r7 * W[0][1])
			r11 = fma(K[20], r10, r8)
			r8 = (r7 * W[1][1])
			r10 = (r7 * W[2][1])
			r6 = fma(r12, W[0][2], r5)
			r5 = fma(r12, W[1][2], r8)
			r8 = fma(r12, W[2][2], r10)
			r10 = fma(r11, W[0][3], r6)
			r6 = (r7 * W[3][1])
			r9 = fma(r11, W[1][3], r5)
			r5 = fma(r11, W[2][3], r8)
			r8 = (r10 + W[0][4])
			r10 = fma(r12, W[3][2], r6)
			r6 = (r9 + W[1][4])
			r9 = (r5 + W[2][4])
			r5 = (r8 * W[7][1])
			r13 = fma(r11, W[3][3], r10)
			r10 = (r9 + 0.20000000298023224)
			r9 = (r8 * W[6][1])
			r8 = fma(r6, W[7][2], r5)
			r5 = (r7 * W[9][1])
			r14 = (r13 + W[3][4])
			r13 = (r7 * W[8][1])
			r15 = fma(r6, W[6][2], r9)
			r9 = fma(r10, W[7][3], r8)
			r8 = fma(r12, W[9][2], r5)
			r5 = (r7 * W[11][1])
			r7 = fma(r12, W[8][2], r13)
			r13 = fma(r10, W[6][3], r15)
			r10 = fma(r14, W[7][4], r9)
			r9 = (1.0 / r10)
			r10 = fma(r11, W[9][3], r8)
			r8 = fma(r12, W[11][2], r5)
			r12 = fma(r14, W[6][4], r13)
			r14 = fma(r11, W[8][3], r7)
			r7 = (r10 + W[9][4])
			r10 = fma(r11, W[11][3], r8)
			r8 = (r12 * r9)
			r12 = (r14 + W[8][4])
			r14 = (r10 + W[11][4])
			r10 = (r8 * r14)
			r2 = r12
			r4 = r7
			r1 = r10
			r3 = r14
			if (not K[18]) then
			else
				r1 = K[26]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

