-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_end__tubu.lua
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
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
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
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[22] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[25] = r6
			else
				K[25] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[22] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r2 * 2.0)
			r10 = floor(r5)
			r5 = (r7 < 0.0)
			r12 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.50999999046325684))
			r9 = (r7 > 0.0)
			r7 = (r9 and 1.0 or 0.0)
			r9 = (r11 * 2.0)
			r6 = floor(r9)
			r9 = (0.0 - r12)
			r12 = (r9 + r7)
			r9 = (r3 + (-0.20000000298023224))
			r7 = (r3 + (-0.73000001907348633))
			r13 = fma((-0.5454544961945148), r5, 0.94999998807907104)
			r14 = (r3 + (-0.87999999523162842))
			r15 = fma(0, r5, 1.0099999904632568)
			r16 = (r10 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma((-0.5454544961945148), r5, 0.94999998807907104)
			r5 = (r10 > 0.0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = fma((-0.19354840260266576), r9, 1.0099999904632568)
			r18 = fma(0, r9, 1.0099999904632568)
			r19 = fma((-0.19354840260266576), r9, 1.0099999904632568)
			r9 = fma(r7, (-1.3333334657881204), 0.82999998331069946)
			r20 = fma(r7, 0, 1.0099999904632568)
			r21 = fma(r7, (-1.3333334657881204), 0.82999998331069946)
			r7 = fma((-1.8333332505491078), r14, 0.62999999523162842)
			r22 = fma(0, r14, 1.0099999904632568)
			r23 = fma((-1.8333332505491078), r14, 0.62999999523162842)
			r14 = (r4 + r2)
			r24 = (r2 + r11)
			r25 = (0.0 - r17)
			r17 = (r25 + r10)
			r10 = fma(r14, 0.5, (-0.5))
			r14 = fma(r24, 0.5, (-0.5))
			r24 = (r3 + 0)
			r25 = (r6 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r10 * 0)
			r10 = (r6 > 0.0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = (r14 * 0)
			r14 = (r3 >= 0)
			r27 = (r14 and 1.0 or 0.0)
			r14 = fma(r24, 0, 1.0099999904632568)
			r28 = fma(r24, 0, 1.0099999904632568)
			r29 = fma(r24, 0, 1.0099999904632568)
			r24 = (0.0 - r26)
			r26 = (r24 + r6)
			r24 = (r4 + r11)
			r6 = (r1 * (-1/0))
			r30 = fma(r27, (-1.0099999904632568), 1.0099999904632568)
			r31 = fma(r25, 2.0, 0)
			r25 = fma(r10, 2.0, 0)
			r10 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = fma(r24, 0.5, (-0.5))
			r24 = (r17 * 0)
			r17 = (r3 >= 0.20000000298023224)
			r35 = (r17 and 1.0 or 0.0)
			r17 = (r26 * 0)
			r26 = (r34 * 0)
			r34 = exp2(r6)
			r6 = fma(r27, (-1.0099999904632568), 1.0099999904632568)
			r36 = fma(r27, (-1.0099999904632568), 1.0099999904632568)
			r37 = (0.0 - r35)
			r38 = fma(r27, r37, r27)
			r37 = (r3 >= 0.50999999046325684)
			r27 = (r37 and 1.0 or 0.0)
			r37 = fma(r26, 2.0, 0)
			r26 = fma(r29, r38, r30)
			r30 = (0.0 - r27)
			r29 = fma(r35, r30, r35)
			r30 = fma(r14, r38, r6)
			r6 = (r3 >= 0.73000001907348633)
			r14 = (r6 and 1.0 or 0.0)
			r6 = fma(r28, r38, r36)
			r38 = fma(r34, (-1), 1)
			r34 = (r31 * r24)
			r36 = fma(r19, r29, r26)
			r19 = fma(r5, r29, r30)
			r5 = (0.0 - r14)
			r30 = fma(r27, r5, r27)
			r5 = (r24 * r10)
			r24 = (r3 >= 0.87999999523162842)
			r27 = (r24 and 1.0 or 0.0)
			r24 = fma(r18, r29, r6)
			r29 = (r12 * 0)
			r12 = fma(r13, r30, r19)
			r13 = fma(r5, (-2.0), r10)
			r10 = (0.0 - r27)
			r5 = fma(r14, r10, r14)
			r10 = fma(r15, r30, r24)
			r24 = fma(r16, r30, r36)
			r36 = (r3 >= 1)
			r3 = (r36 and 1.0 or 0.0)
			r36 = (r25 * r17)
			r30 = fma(r34, (-2.0), r31)
			r31 = (r37 * r29)
			r34 = (r17 * r32)
			r17 = (r29 * r33)
			r29 = fma(r9, r5, r12)
			r9 = fma(r20, r5, r10)
			r10 = A.ScaleAttr[2]
			r20 = (0.0 - r3)
			r12 = fma(r27, r20, r27)
			r27 = fma(r36, (-2.0), r25)
			r36 = fma(r31, (-2.0), r37)
			r37 = fma(r34, (-2.0), r32)
			r32 = (r4 + (-0.5))
			r4 = fma(r17, (-2.0), r33)
			r33 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = fma(r21, r5, r24)
			r21 = fma(r7, r12, r29)
			r7 = A.ScaleAttr[3]
			r29 = fma(r32, 0, r13)
			r13 = fma(r33, 0, r4)
			r33 = fma(r11, 0, r37)
			r37 = fma(r22, r12, r9)
			r9 = fma(r23, r12, r2)
			r2 = A.ScaleAttr[4]
			r12 = fma(r3, 0.40999999642372131, r21)
			r21 = fma(r30, r38, r29)
			r30 = fma(r36, r38, r13)
			r13 = (r1 + D[2][4])
			r1 = fma(r3, 1.0099999904632568, r37)
			r37 = fma(r27, r38, r33)
			r33 = fma(r3, 0.40999999642372131, r9)
			r9 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r38 = A.LocalVecAttr[3]
			r27 = (r8 * r12)
			r8 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r36 = A.LocalPosAttr[3]
			r29 = (r13 * r13)
			r23 = (r1 * r10)
			r10 = cos(r30)
			r1 = (r29 * 0)
			r29 = sin(r30)
			r30 = cos(r21)
			K[26] = (r23 * D[3][3])
			r23 = sin(r21)
			r21 = (r33 * r7)
			r33 = cos(r37)
			K[13] = (r27 * D[3][2])
			r27 = sin(r37)
			r37 = (r1 * 0.5)
			r7 = (r37 * (-1))
			r37 = (r1 * 0.5)
			r22 = (r37 * 0)
			r37 = (r1 * 0.5)
			r1 = (r37 * 0)
			r37 = fma(r13, r9, r1)
			K[19] = (r21 * D[3][4])
			K[18] = (r10 * r33)
			K[24] = (0.0 - r29)
			r21 = (r30 * r33)
			r1 = (r23 * r27)
			K[28] = (r10 * r30)
			r9 = fma(r13, r3, r7)
			r3 = (r30 * r27)
			K[7] = fma(r29, r21, r1)
			r30 = (r23 * r33)
			K[10] = (r10 * r27)
			K[11] = (r10 * r23)
			r23 = fma(r37, r2, r8)
			r8 = fma(r9, r2, r12)
			r9 = (0.0 - r30)
			K[30] = fma(r29, r3, r9)
			r9 = (0.0 - r3)
			K[15] = fma(r29, r30, r9)
			r30 = fma(r13, r38, r22)
			K[17] = fma(r29, r1, r21)
			r21 = (r23 * D[4][1])
			r1 = (r23 * D[6][1])
			r29 = fma(r30, r2, r36)
			r30 = (r23 * D[5][1])
			r23 = fma(r8, D[4][2], r21)
			r21 = fma(r8, D[5][2], r30)
			r30 = fma(r29, D[4][3], r23)
			r23 = fma(r8, D[6][2], r1)
			r8 = fma(r29, D[5][3], r21)
			K[21] = (r30 + D[4][4])
			r30 = fma(r29, D[6][3], r23)
			K[14] = (r8 + D[5][4])
			K[16] = (r30 + D[6][4])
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
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r8)
			r8 = (K[13] * r6)
			r6 = (r5 * K[24])
			r9 = (K[19] * r7)
			r7 = fma(r8, K[18], r6)
			r6 = (r5 * K[28])
			r10 = fma(r8, K[7], r6)
			r6 = fma(K[10], r9, r7)
			r7 = (r5 * K[11])
			r11 = fma(K[30], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[15], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[29])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[17], r9, r5)
			r5 = fma(r7, K[23], r11)
			r11 = (r10 * K[8])
			r8 = fma(0.0, r9, r12)
			r9 = (0.0 + r6)
			r6 = (r10 * K[27])
			r10 = (r8 + 1.0)
			r8 = fma(r9, K[20], r5)
			r5 = fma(r7, K[25], r11)
			r11 = fma(r7, K[22], r6)
			r7 = fma(K[21], r10, r8)
			r8 = fma(r9, K[12], r5)
			r5 = fma(r9, K[9], r11)
			r11 = (r7 * W[10][1])
			r9 = fma(K[14], r10, r8)
			r8 = (r7 * W[9][1])
			r6 = fma(K[16], r10, r5)
			r5 = (r7 * W[8][1])
			r10 = (r7 * W[11][1])
			r7 = fma(r9, W[10][2], r11)
			r11 = fma(r9, W[9][2], r8)
			r8 = fma(r9, W[8][2], r5)
			r5 = fma(r9, W[11][2], r10)
			r10 = fma(r6, W[10][3], r7)
			r7 = fma(r6, W[9][3], r11)
			r11 = fma(r6, W[8][3], r8)
			r8 = fma(r6, W[11][3], r5)
			r5 = (r10 + W[10][4])
			r10 = (r7 + W[9][4])
			r7 = (r11 + W[8][4])
			r11 = (r8 + W[11][4])
			r2 = r7
			r4 = r10
			r1 = r5
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

