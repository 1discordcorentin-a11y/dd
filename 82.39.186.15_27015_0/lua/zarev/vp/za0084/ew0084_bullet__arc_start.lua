-- oink.industries
-- lua source: lua/zarev/vp/za0084/ew0084_bullet__arc_start.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			K[12] = r5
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
				K[16] = r10
			else
				K[16] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[13] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[28] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[12] = r11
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
				K[28] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[18] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[9] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[24] = r2
			else
				K[24] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[18] = r2
			end
			if (not r9) then
				K[9] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = (r4 * 2.0)
			r13 = floor(r2)
			r2 = A.RandomAttr[3]
			r12 = (r3 + 0)
			r11 = (r13 < 0.0)
			r8 = (r11 and 1.0 or 0.0)
			r11 = (r13 > 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = fma(r12, 0.99999981373548097, 0.37000000476837158)
			r5 = fma(r12, 0.56250003492459733, 0.37000000476837158)
			r10 = fma(r12, 0.99999981373548097, 0.37000000476837158)
			r12 = (r9 * 2.0)
			r7 = (0.0 - r8)
			r8 = (r7 + r13)
			r13 = floor(r12)
			r12 = (r3 + (-0.34000000357627869))
			r7 = (r3 + (-0.15999999642372131))
			r6 = (r3 >= 0)
			r15 = (r6 and 1.0 or 0.0)
			r6 = fma(0.33333336343668812, r12, 0.63999998569488525)
			r16 = fma(0.24242418221753292, r12, 0.54000002145767212)
			r17 = fma(0.33333336343668812, r12, 0.63999998569488525)
			r12 = fma(0.61111116630059481, r7, 0.52999997138977051)
			r18 = fma(0.44444449963392818, r7, 0.46000000834465027)
			r19 = fma(0.61111116630059481, r7, 0.52999997138977051)
			r7 = (r2 * 2.0)
			r20 = (r3 + (-0.67000001668930054))
			r21 = floor(r7)
			r7 = (r3 >= 0.15999999642372131)
			r22 = (r7 and 1.0 or 0.0)
			r7 = (r13 < 0.0)
			r23 = (r7 and 1.0 or 0.0)
			r7 = fma(r20, 0.15151519530185328, 0.75)
			r24 = fma(r20, 0.18181819823819498, 0.62000000476837158)
			r25 = fma(r15, (-0.37000000476837158), 0.37000000476837158)
			r26 = fma(r20, 0.15151519530185328, 0.75)
			r20 = (r13 > 0.0)
			r13 = (r20 and 1.0 or 0.0)
			r20 = fma(r15, (-0.37000000476837158), 0.37000000476837158)
			r27 = fma(r15, (-0.37000000476837158), 0.37000000476837158)
			r28 = (0.0 - r22)
			r29 = fma(r15, r28, r15)
			r15 = (r21 < 0.0)
			r28 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r23)
			r23 = (r15 + r13)
			r13 = (r21 > 0.0)
			r21 = (r13 and 1.0 or 0.0)
			r13 = fma(r11, r29, r25)
			r25 = (r4 + r9)
			r11 = (r9 + r2)
			r15 = (r3 >= 0.34000000357627869)
			r30 = (r15 and 1.0 or 0.0)
			r15 = (r4 + r2)
			r31 = (0.0 - r28)
			r28 = (r31 + r21)
			r21 = fma(r5, r29, r20)
			r20 = fma(r25, 0.5, (-0.5))
			r25 = fma(r11, 0.5, (-0.5))
			r11 = (0.0 - r30)
			r5 = fma(r22, r11, r22)
			r11 = (r3 >= 0.67000001668930054)
			r22 = (r11 and 1.0 or 0.0)
			r11 = fma(r15, 0.5, (-0.5))
			r15 = (r20 * 0)
			r20 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = fma(r10, r29, r27)
			r27 = (r25 * 0)
			r25 = fma(r18, r5, r21)
			r21 = (0.0 - r22)
			r18 = fma(r30, r21, r30)
			r21 = (r11 * 0)
			r11 = fma(r19, r5, r33)
			r33 = fma(r15, 2.0, 0)
			r15 = fma(r27, 2.0, 0.01745329238474369)
			r27 = fma(r12, r5, r13)
			r5 = (r23 * 0)
			r23 = (r28 * 1)
			r28 = fma(r16, r18, r25)
			r25 = fma(r21, 2.0, 0)
			r21 = (r8 * 0)
			r8 = (r3 >= 1)
			r3 = (r8 and 1.0 or 0.0)
			r8 = fma(r17, r18, r11)
			r11 = A.ScaleAttr[2]
			r17 = fma(r6, r18, r27)
			r6 = (r15 * r23)
			r18 = (r33 * r5)
			r27 = (r25 * r21)
			r16 = (r5 * r20)
			r5 = (r23 * r31)
			r23 = (0.0 - r3)
			r12 = fma(r22, r23, r22)
			r22 = (r21 * r32)
			r21 = fma(r18, (-2.0), r33)
			r33 = fma(r6, (-2.0), r15)
			r6 = fma(r16, (-2.0), r20)
			r20 = fma(r5, (-2.0), r31)
			r31 = fma(r7, r12, r17)
			r7 = fma(r22, (-2.0), r32)
			r32 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = (r2 + (-0.5))
			r2 = fma(r24, r12, r28)
			r28 = A.ScaleAttr[4]
			r24 = fma(r32, 6.2831854820251465, r6)
			r6 = fma(r4, 6.2831854820251465, r20)
			r20 = fma(r27, (-2.0), r25)
			r25 = fma(r26, r12, r8)
			r8 = A.ScaleAttr[3]
			r26 = fma(r9, 6.2831854820251465, r7)
			r9 = fma(r3, 0.68000000715255737, r2)
			r2 = (r1 + D[2][4])
			r7 = fma(r21, r1, r24)
			r24 = fma(r33, r1, r6)
			r6 = fma(r3, 0.80000001192092896, r25)
			r25 = fma(r20, r1, r26)
			r1 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r33 = (r9 * r11)
			r11 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r12 = (r2 * r2)
			r27 = fma(r3, 0.80000001192092896, r31)
			r3 = sin(r25)
			r31 = (r12 * 0)
			r12 = cos(r25)
			r25 = cos(r7)
			K[11] = (r33 * D[3][3])
			r33 = sin(r7)
			r7 = (r14 * r27)
			r27 = cos(r24)
			r14 = (r6 * r8)
			r6 = sin(r24)
			r24 = (r31 * 0.5)
			r8 = (r24 * 0)
			r24 = (r31 * 0.5)
			r4 = (r24 * 0)
			r24 = (r31 * 0.5)
			r31 = (r24 * (-1))
			K[21] = (r7 * D[3][2])
			r7 = fma(r2, r1, r4)
			K[7] = (r12 * r27)
			K[8] = (0.0 - r3)
			K[26] = (r14 * D[3][4])
			K[27] = (r12 * r25)
			r14 = (r25 * r27)
			r1 = (r33 * r6)
			r4 = (r25 * r6)
			r25 = (r33 * r27)
			K[29] = (r12 * r6)
			K[10] = fma(r3, r14, r1)
			K[14] = (r12 * r33)
			r12 = fma(r2, r20, r31)
			r31 = fma(r2, r26, r8)
			r2 = (0.0 - r25)
			K[30] = fma(r3, r4, r2)
			r2 = fma(r7, r28, r11)
			r7 = (0.0 - r4)
			K[19] = fma(r3, r25, r7)
			K[17] = fma(r3, r1, r14)
			r14 = fma(r12, r28, r9)
			r12 = (r2 * D[4][1])
			r9 = (r2 * D[6][1])
			r3 = (r2 * D[5][1])
			r2 = fma(r31, r28, r21)
			r21 = fma(r14, D[4][2], r12)
			r12 = fma(r14, D[5][2], r3)
			r3 = fma(r2, D[4][3], r21)
			r21 = fma(r14, D[6][2], r9)
			r9 = fma(r2, D[5][3], r12)
			K[15] = (r3 + D[4][4])
			r3 = fma(r2, D[6][3], r21)
			K[20] = (r9 + D[5][4])
			K[23] = (r3 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[11] * r8)
			r8 = (K[21] * r6)
			r6 = (r5 * K[8])
			r9 = fma(r8, K[7], r6)
			r6 = (K[26] * r7)
			r7 = (r5 * K[27])
			r10 = fma(r8, K[10], r7)
			r7 = fma(K[29], r6, r9)
			r9 = (r5 * K[14])
			r11 = (0.0 * r5)
			r5 = fma(K[30], r6, r10)
			r10 = (0.0 + r7)
			r7 = fma(r8, K[19], r9)
			r9 = fma(0.0, r8, r11)
			r8 = (0.0 + r5)
			r5 = (r10 * K[22])
			r11 = fma(K[17], r6, r7)
			r7 = (r10 * K[16])
			r12 = fma(0.0, r6, r9)
			r9 = fma(r8, K[13], r5)
			r5 = (0.0 + r11)
			r11 = (r10 * K[12])
			r10 = fma(r8, K[28], r7)
			r7 = fma(r5, K[9], r9)
			r9 = (r12 + 1.0)
			r12 = fma(r8, K[25], r11)
			r8 = fma(r5, K[24], r10)
			r10 = fma(K[15], r9, r7)
			r7 = fma(r5, K[18], r12)
			r12 = fma(K[20], r9, r8)
			r8 = (r10 * W[0][1])
			r5 = (r10 * W[2][1])
			r11 = fma(K[23], r9, r7)
			r9 = (r10 * W[1][1])
			r7 = (r10 * W[9][1])
			r6 = fma(r12, W[0][2], r8)
			r8 = fma(r12, W[2][2], r5)
			r5 = fma(r12, W[1][2], r9)
			r9 = (r10 * W[3][1])
			r13 = fma(r12, W[9][2], r7)
			r7 = fma(r11, W[0][3], r6)
			r6 = fma(r11, W[2][3], r8)
			r8 = fma(r11, W[1][3], r5)
			r5 = fma(r12, W[3][2], r9)
			r9 = fma(r11, W[9][3], r13)
			r13 = (r7 + W[0][4])
			r7 = (r6 + W[2][4])
			r6 = (r8 + W[1][4])
			r8 = fma(r11, W[3][3], r5)
			r5 = (r9 + W[9][4])
			r9 = (r13 * W[7][1])
			r14 = (r7 + 0.5)
			r7 = (r13 * W[6][1])
			r13 = (r8 + W[3][4])
			r8 = fma(r6, W[7][2], r9)
			r9 = fma(r6, W[6][2], r7)
			r6 = (r10 * W[11][1])
			r7 = (r10 * W[8][1])
			r10 = fma(r14, W[7][3], r8)
			r8 = fma(r14, W[6][3], r9)
			r14 = fma(r12, W[11][2], r6)
			r6 = fma(r12, W[8][2], r7)
			r7 = fma(r13, W[7][4], r10)
			r10 = (1.0 / r7)
			r7 = fma(r13, W[6][4], r8)
			r13 = fma(r11, W[11][3], r14)
			r14 = fma(r11, W[8][3], r6)
			r6 = (r13 + W[11][4])
			r13 = (r14 + W[8][4])
			r14 = (r7 * r10)
			r7 = (r14 * r6)
			r4 = r13
			r3 = r5
			r1 = r7
			r2 = r6
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

