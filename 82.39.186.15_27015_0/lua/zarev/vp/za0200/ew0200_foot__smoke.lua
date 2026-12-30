-- oink.industries
-- lua source: lua/zarev/vp/za0200/ew0200_foot__smoke.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r11 = (r6 > 0.0)
			r6 = (r5 > 0.0)
			r5 = r7
			if r10 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = mn(0.0, r4)
			r13 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r13 = 0
			end
			K[21] = r13
			if r6 then
				r14 = rsq(r9)
				r9 = r14
			else
				r9 = 0
			end
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = r9
			if r10 then
				r15 = (r13 * D[9][1])
				K[28] = r15
			else
				K[28] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r16 = r15
			else
				r16 = 0
			end
			K[31] = r16
			if r11 then
				r16 = (r8 * D[9][2])
				r15 = r16
			else
				r15 = 0
			end
			K[27] = r15
			if r11 then
				r15 = (r8 * D[10][2])
				r2 = r15
			end
			K[8] = r2
			if (not r11) then
				K[8] = 0
			end
			r2 = (r12 + r7)
			if r10 then
				r7 = (r13 * D[8][1])
				r5 = r7
			end
			K[18] = r5
			if r10 then
				r5 = (r13 * D[10][1])
				K[21] = r5
			end
			if (not r10) then
				K[18] = 0
			end
			if (not r11) then
				K[27] = 0
			end
			if (not r11) then
				K[31] = 0
			end
			if r6 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[23] = r10
			if r6 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[11] = r11
			if r6 then
				r11 = (r9 * D[10][3])
				r14 = r11
			end
			K[15] = r14
			if (not r6) then
				K[15] = 0
			end
			if (not r6) then
				K[11] = 0
			end
			if (not r6) then
				K[23] = 0
			end
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r11 = (r4 + r6)
			r9 = (r6 + r14)
			r10 = (r4 + r14)
			r5 = fma(r11, 0.5, (-0.5))
			r11 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r13 = floor(r10)
			r10 = (r13 < 0.0)
			r7 = (r10 and 1.0 or 0.0)
			r10 = (r14 * 2.0)
			r12 = (r13 > 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = floor(r10)
			r10 = (r3 + 0)
			r15 = (r6 * 2.0)
			r8 = floor(r15)
			r15 = fma(r10, 2.2105265097935138, 0.23999999463558197)
			r16 = fma(r10, 2.2105265097935138, 0.23999999463558197)
			r17 = fma(r10, 2.2105265097935138, 0.23999999463558197)
			r10 = (r3 + (-0.18999999761581421))
			r18 = (r3 + (-0.37999999523162842))
			r19 = (0.0 - r7)
			r7 = (r19 + r13)
			r19 = fma(1.1052630588288441, r10, 0.6600000262260437)
			r13 = fma(1.1052630588288441, r10, 0.6600000262260437)
			r20 = fma(1.1052630588288441, r10, 0.6600000262260437)
			r10 = (r3 + (-0.6600000262260437))
			r21 = fma(0.28571419448269669, r18, 0.87000000476837158)
			r22 = (r8 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(0.28571419448269669, r18, 0.87000000476837158)
			r24 = (r8 > 0.0)
			r8 = (r24 and 1.0 or 0.0)
			r24 = fma(0.28571419448269669, r18, 0.87000000476837158)
			r18 = (r12 < 0.0)
			r25 = (r18 and 1.0 or 0.0)
			r18 = (r12 > 0.0)
			r12 = (r18 and 1.0 or 0.0)
			r18 = (r3 >= 0)
			r26 = (r18 and 1.0 or 0.0)
			r18 = (r3 >= 0.18999999761581421)
			r27 = (r18 and 1.0 or 0.0)
			r18 = fma(0.14705886993441561, r10, 0.94999998807907104)
			r28 = fma(0.14705886993441561, r10, 0.94999998807907104)
			r29 = fma(0.14705886993441561, r10, 0.94999998807907104)
			r10 = (0.0 - r23)
			r23 = (r10 + r8)
			r8 = (0.0 - r25)
			r25 = (r8 + r12)
			r12 = (r1 * (-0.043943305035189187))
			r8 = fma(r26, (-0.23999999463558197), 0.23999999463558197)
			r10 = (0.0 - r27)
			r30 = fma(r26, r10, r26)
			r10 = (r5 * 0.034906584769487381)
			r5 = fma(r26, (-0.23999999463558197), 0.23999999463558197)
			r31 = fma(r26, (-0.23999999463558197), 0.23999999463558197)
			r26 = (r9 * 0)
			r9 = (r3 >= 0.37999999523162842)
			r32 = (r9 and 1.0 or 0.0)
			r9 = fma(r10, 2.0, (-0.069813169538974762))
			r10 = exp2(r12)
			r12 = fma(r15, r30, r8)
			r8 = fma(r26, 2.0, 0)
			r26 = fma(r16, r30, r5)
			r5 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r33 = fma(r17, r30, r31)
			r30 = (0.0 - r32)
			r31 = fma(r27, r30, r27)
			r27 = (r3 >= 0.6600000262260437)
			r30 = (r27 and 1.0 or 0.0)
			r27 = (r11 * 0)
			r11 = (r23 * 0)
			r23 = (r25 * 0)
			r25 = fma(r19, r31, r12)
			r12 = A.ScaleAttr[2]
			r19 = (0.0 - r30)
			r17 = fma(r32, r19, r32)
			r19 = fma(r27, 2.0, 0)
			r27 = fma(r10, (-33.33336512250753), 33.33336512250753)
			r10 = (r7 * 0)
			r7 = fma(r13, r31, r26)
			r26 = fma(r21, r17, r25)
			r25 = fma(r20, r31, r33)
			r20 = A.ScaleAttr[3]
			r31 = (r9 * r11)
			r33 = A.ScaleAttr[4]
			r21 = (r19 * r23)
			r13 = fma(r22, r17, r7)
			r22 = fma(r24, r17, r25)
			r17 = (r1 + D[2][4])
			r1 = fma(r31, (-2.0), r9)
			r9 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r25 = fma(r21, (-2.0), r19)
			r19 = (r3 >= 1)
			r3 = (r19 and 1.0 or 0.0)
			r19 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r32 = (r11 * r5)
			r11 = (r23 * r16)
			r23 = (r8 * r10)
			r34 = (r10 * r15)
			r10 = (0.0 - r3)
			r35 = fma(r30, r10, r30)
			r30 = fma(r11, (-2.0), r16)
			r16 = fma(r23, (-2.0), r8)
			r8 = fma(r34, (-2.0), r15)
			r15 = fma(r32, (-2.0), r5)
			r5 = fma(r18, r35, r26)
			r18 = fma(r28, r35, r13)
			r28 = fma(r29, r35, r22)
			r29 = (r4 + (-0.5))
			r4 = (r14 + (-0.5))
			r14 = (r6 + (-0.5))
			r6 = ((-0.15200313166341733) * r17)
			r35 = exp2(r6)
			r6 = fma((-9.4912190572137671), r35, 9.4912190572137671)
			r35 = (0.0 - r6)
			r6 = (r35 + r17)
			r35 = (r6 * 9.9999976158147774)
			r6 = (r35 * 9.9999997473787516e-05)
			r35 = (r6 * 0)
			r22 = (r6 * (-1))
			r13 = (r6 * 0)
			r6 = ((-0.15200313166341733) * r17)
			r17 = exp2(r6)
			r6 = fma(r17, (-9.9999976158147774), 9.9999976158147774)
			r17 = fma(r14, 6.2831854820251465, r30)
			r30 = fma(r6, r9, r35)
			r9 = fma(r29, 6.2831854820251465, r15)
			r29 = fma(r4, 6.2831854820251465, r8)
			r4 = fma(r3, 1, r5)
			r5 = fma(r3, 1, r18)
			r18 = fma(r6, r31, r22)
			r22 = fma(r3, 1, r28)
			r28 = fma(r6, r24, r13)
			r13 = fma(r30, r33, r19)
			r19 = fma(r1, r27, r9)
			r1 = fma(r16, r27, r29)
			r16 = fma(r25, r27, r17)
			r27 = (r22 * r20)
			r22 = (r2 * r4)
			r2 = fma(r28, r33, r7)
			r7 = fma(r18, r33, r21)
			r18 = (r13 * D[5][1])
			r33 = (r5 * r12)
			r5 = (r13 * D[4][1])
			r12 = (r13 * D[6][1])
			K[30] = (r27 * D[3][4])
			r27 = cos(r1)
			K[7] = (r22 * D[3][2])
			r22 = cos(r16)
			r13 = sin(r16)
			r16 = fma(r7, D[5][2], r18)
			r18 = sin(r1)
			r1 = fma(r7, D[4][2], r5)
			r5 = sin(r19)
			K[9] = (r33 * D[3][3])
			r33 = cos(r19)
			r19 = fma(r7, D[6][2], r12)
			r7 = fma(r2, D[4][3], r1)
			r1 = fma(r2, D[5][3], r16)
			r16 = fma(r2, D[6][3], r19)
			K[14] = (r27 * r22)
			K[13] = (r27 * r13)
			K[20] = (r7 + D[4][4])
			r7 = (r22 * r5)
			K[26] = (r27 * r5)
			r2 = (r22 * r33)
			K[24] = (r27 * r33)
			r27 = (r13 * r5)
			r5 = (r13 * r33)
			K[34] = (0.0 - r18)
			r13 = (0.0 - W[17][1])
			r33 = (K[20] + r13)
			K[25] = (r1 + D[5][4])
			K[32] = fma(r18, r2, r27)
			r1 = (0.0 - r5)
			K[29] = fma(r18, r7, r1)
			r1 = (r33 * r33)
			r33 = (0.0 - r7)
			K[33] = fma(r18, r5, r33)
			r33 = (0.0 - W[17][2])
			r5 = (K[25] + r33)
			K[12] = (r16 + D[6][4])
			K[10] = fma(r18, r27, r2)
			r2 = fma(r5, r5, r1)
			r5 = (0.0 - W[17][3])
			r1 = (K[12] + r5)
			r5 = fma(r1, r1, r2)
			r2 = sqrt(r5)
			r5 = mn(r2, 1)
			K[16] = (r5 * 1)
			K[22] = (0.0 - K[20])
			K[17] = (0.0 - K[25])
			K[19] = (0.0 - K[12])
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
			r6 = (K[30] * r7)
			r7 = (K[7] * r8)
			r8 = (K[9] * r5)
			r5 = (r8 * K[34])
			r9 = (r8 * K[24])
			r10 = fma(r7, K[14], r5)
			r5 = (r8 * K[26])
			r11 = fma(r7, K[32], r9)
			r9 = fma(K[13], r6, r10)
			r10 = (0.0 * r8)
			r8 = fma(r7, K[29], r5)
			r5 = fma(K[33], r6, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r7, r10)
			r10 = fma(K[10], r6, r8)
			r8 = (0.0 + r5)
			r5 = (r11 * K[18])
			r7 = fma(0.0, r6, r9)
			r9 = (0.0 + r10)
			r10 = (r11 * K[28])
			r6 = fma(r8, K[31], r5)
			r5 = (r11 * K[21])
			r11 = (r7 + 1.0)
			r7 = fma(r8, K[27], r10)
			r10 = fma(r9, K[23], r6)
			r6 = fma(r8, K[8], r5)
			r8 = fma(r9, K[11], r7)
			r7 = fma(K[20], r11, r10)
			r10 = fma(r9, K[15], r6)
			r6 = fma(K[25], r11, r8)
			r8 = (K[22] + r7)
			r7 = fma(K[12], r11, r10)
			r11 = (K[17] + r6)
			r6 = fma(K[16], r8, K[20])
			r8 = (K[19] + r7)
			r7 = fma(K[16], r11, K[25])
			r11 = (r6 * W[0][1])
			r10 = fma(K[16], r8, K[12])
			r8 = (r6 * W[1][1])
			r9 = (r6 * W[2][1])
			r5 = fma(r7, W[0][2], r11)
			r11 = fma(r7, W[1][2], r8)
			r8 = fma(r7, W[2][2], r9)
			r9 = (r6 * W[3][1])
			r12 = fma(r10, W[0][3], r5)
			r5 = fma(r10, W[1][3], r11)
			r11 = fma(r10, W[2][3], r8)
			r8 = (r12 + W[0][4])
			r12 = fma(r7, W[3][2], r9)
			r9 = (r5 + W[1][4])
			r5 = (r11 + W[2][4])
			r11 = (r8 * W[7][1])
			r13 = fma(r10, W[3][3], r12)
			r12 = (r8 * W[6][1])
			r8 = (r5 + 0)
			r5 = fma(r9, W[7][2], r11)
			r11 = (r13 + W[3][4])
			r13 = fma(r9, W[6][2], r12)
			r9 = (r6 * W[11][1])
			r12 = fma(r8, W[7][3], r5)
			r5 = (r6 * W[9][1])
			r14 = (r6 * W[8][1])
			r6 = fma(r8, W[6][3], r13)
			r13 = fma(r7, W[11][2], r9)
			r9 = fma(r11, W[7][4], r12)
			r12 = (1.0 / r9)
			r9 = fma(r7, W[9][2], r5)
			r5 = fma(r7, W[8][2], r14)
			r14 = fma(r11, W[6][4], r6)
			r6 = fma(r10, W[11][3], r13)
			r13 = fma(r10, W[9][3], r9)
			r9 = fma(r10, W[8][3], r5)
			r10 = (r6 + W[11][4])
			r6 = (r14 * r12)
			r12 = (r13 + W[9][4])
			r13 = (r9 + W[8][4])
			r9 = (r6 * r10)
			r2 = r13
			r4 = r12
			r1 = r9
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

