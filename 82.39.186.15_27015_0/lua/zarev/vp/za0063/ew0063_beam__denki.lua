-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_beam__denki.lua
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
			r7 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r7 > 0.0)
			r7 = (r5 > 0.0)
			if r10 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = mn(0.0, r4)
			r12 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r12 = 0
			end
			K[25] = r12
			if r7 then
				r13 = rsq(r9)
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r5 + (-0.0))
			r5 = clamp(r13, 0.0, 1.0)
			r13 = r9
			if r10 then
				r14 = (r12 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[21] = r15
			if r10 then
				r15 = (r12 * D[9][1])
				K[30] = r15
			else
				K[30] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r14 = r15
			else
				r14 = 0
			end
			K[23] = r14
			if r11 then
				r14 = (r8 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[9] = r15
			if r10 then
				r15 = (r12 * D[10][1])
				K[25] = r15
			end
			r15 = (r5 + r6)
			if r11 then
				r5 = (r8 * D[10][2])
				r2 = r5
			end
			K[26] = r2
			if (not r10) then
				K[21] = 0
			end
			if (not r11) then
				K[26] = 0
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if r7 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[20] = r10
			if r7 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[28] = r11
			if r7 then
				r11 = (r9 * D[10][3])
				r13 = r11
			end
			K[14] = r13
			if (not r7) then
				K[14] = 0
			end
			if (not r7) then
				K[28] = 0
			end
			if (not r7) then
				K[20] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = (r4 * 2.0)
			r13 = floor(r7)
			r7 = A.RandomAttr[3]
			r11 = A.RandomAttr[2]
			r9 = (r13 < 0.0)
			r10 = (r9 and 1.0 or 0.0)
			r9 = (r13 > 0.0)
			r13 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r10)
			r10 = (r9 + r13)
			r9 = (r3 + 0)
			r13 = (r3 + (-0.12999999523162842))
			r2 = fma(r9, 2.0769232356336751, 0.40999999642372131)
			r5 = fma(r9, 0, 1)
			r8 = fma(r9, 2.0769232356336751, 0.40999999642372131)
			r9 = fma(1.1176469350768743, r13, 0.68000000715255737)
			r6 = fma(0, r13, 1)
			r12 = fma(1.1176469350768743, r13, 0.68000000715255737)
			r13 = (r11 * 2.0)
			r14 = (r7 * 2.0)
			r16 = floor(r14)
			r14 = floor(r13)
			r13 = (r3 + (-0.30000001192092896))
			r17 = (r3 >= 0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r3 >= 0.12999999523162842)
			r19 = (r17 and 1.0 or 0.0)
			r17 = fma(r13, 0.29999990065892934, 0.87000000476837158)
			r20 = fma(r13, 0, 1)
			r21 = fma(r13, 0.29999990065892934, 0.87000000476837158)
			r13 = (r3 + (-0.60000002384185791))
			r22 = fma(r18, (-0.40999999642372131), 0.40999999642372131)
			r23 = (r14 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r4 + r7)
			r25 = (r14 > 0.0)
			r14 = (r25 and 1.0 or 0.0)
			r25 = fma(r18, (-1), 1)
			r26 = (r16 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r13, 0.10000005960464833, 0.95999997854232788)
			r28 = (r16 > 0.0)
			r16 = (r28 and 1.0 or 0.0)
			r28 = (0.0 - r19)
			r29 = fma(r18, r28, r18)
			r28 = fma(r13, 0, 1)
			r30 = fma(r13, 0.10000005960464833, 0.95999997854232788)
			r13 = fma(r18, (-0.40999999642372131), 0.40999999642372131)
			r18 = (0.0 - r27)
			r27 = (r18 + r16)
			r18 = fma(r5, r29, r25)
			r5 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r31 = (r11 + r7)
			r32 = (r3 >= 0.30000001192092896)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (0.0 - r24)
			r24 = (r32 + r14)
			r14 = (r4 + r11)
			r32 = fma(r23, 0.5, (-0.5))
			r23 = fma(r2, r29, r22)
			r22 = fma(r31, 0.5, (-0.5))
			r31 = (0.0 - r33)
			r2 = fma(r19, r31, r19)
			r31 = (r3 >= 0.60000002384185791)
			r19 = (r31 and 1.0 or 0.0)
			r31 = fma(r14, 0.5, (-0.5))
			r14 = (r32 * 0)
			r32 = (r22 * 0)
			r22 = fma(r8, r29, r13)
			r29 = fma(r9, r2, r23)
			r23 = (0.0 - r19)
			r9 = fma(r33, r23, r33)
			r33 = (r24 * 0)
			r24 = (r31 * 0)
			r31 = fma(r14, 2.0, 0)
			r14 = (r10 * 0)
			r10 = fma(r6, r2, r18)
			r6 = (r1 * (-0.73696553683865695))
			r18 = fma(r32, 2.0, 0)
			r32 = fma(r12, r2, r22)
			r2 = (r27 * 0)
			r27 = fma(r17, r9, r29)
			r29 = fma(r24, 2.0, 0)
			r24 = (r31 * r14)
			r17 = fma(r20, r9, r10)
			r20 = (r14 * r16)
			r14 = (r18 * r2)
			r10 = (r2 * r25)
			r2 = exp2(r6)
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = (r29 * r33)
			r12 = (r33 * r5)
			r33 = fma(r20, (-2.0), r16)
			r16 = fma(r21, r9, r32)
			r9 = A.ScaleAttr[2]
			r21 = fma(r10, (-2.0), r25)
			r25 = (0.0 - r3)
			r10 = fma(r19, r25, r19)
			r19 = (r11 + (-0.5))
			r11 = fma(r6, (-2.0), r29)
			r29 = fma(r14, (-2.0), r18)
			r14 = fma(r24, (-2.0), r31)
			r31 = fma(r12, (-2.0), r5)
			r5 = (r4 + (-0.5))
			r4 = fma(r26, r10, r27)
			r26 = fma(r2, (-2.5000001490116208), 2.5000001490116208)
			r2 = (r7 + (-0.5))
			r7 = fma(r19, 6.2831854820251465, r21)
			r19 = fma(r28, r10, r17)
			r28 = fma(r30, r10, r16)
			r30 = A.ScaleAttr[3]
			r16 = fma(r5, 0, r31)
			r5 = fma(r3, 1, r4)
			r4 = fma(r2, 0, r33)
			r2 = fma(r29, r26, r7)
			r7 = (r1 + D[2][4])
			r1 = fma(r3, 1, r19)
			r19 = fma(r3, 1, r28)
			r28 = fma(r11, r26, r16)
			r11 = A.ScaleAttr[4]
			r16 = (r15 * r5)
			r5 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r29 = fma(r14, r26, r4)
			r4 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r33 = (r7 * r7)
			r31 = (r1 * r9)
			r1 = cos(r28)
			r9 = sin(r28)
			r28 = (r33 * 0)
			r33 = sin(r29)
			r10 = cos(r29)
			K[10] = (r31 * D[3][3])
			r31 = cos(r2)
			r29 = (r19 * r30)
			r19 = sin(r2)
			K[17] = (r16 * D[3][2])
			r16 = (r28 * 0.5)
			r2 = (r16 * (-1))
			r16 = (r28 * 0.5)
			r30 = (r16 * 0)
			r16 = (r28 * 0.5)
			r28 = (r16 * 0)
			r16 = fma(r7, r5, r28)
			K[7] = (r29 * D[3][4])
			K[8] = (r10 * r31)
			K[29] = (0.0 - r33)
			K[27] = (r10 * r1)
			r29 = (r1 * r31)
			r5 = (r9 * r19)
			r28 = fma(r7, r15, r2)
			r15 = (r1 * r19)
			r1 = (r9 * r31)
			K[11] = (r10 * r19)
			K[13] = fma(r33, r29, r5)
			K[12] = (r10 * r9)
			r9 = fma(r7, r3, r30)
			r30 = (0.0 - r1)
			K[16] = fma(r33, r15, r30)
			r30 = fma(r16, r11, r4)
			r16 = (0.0 - r15)
			K[19] = fma(r33, r1, r16)
			r16 = fma(r28, r11, r26)
			K[24] = fma(r33, r5, r29)
			r29 = (r30 * D[4][1])
			r33 = (r30 * D[6][1])
			r5 = fma(r9, r11, r14)
			r14 = (r30 * D[5][1])
			r30 = fma(r16, D[4][2], r29)
			r29 = fma(r16, D[5][2], r14)
			r14 = fma(r5, D[4][3], r30)
			r30 = fma(r16, D[6][2], r33)
			r33 = fma(r5, D[5][3], r29)
			K[15] = (r14 + D[4][4])
			r14 = fma(r5, D[6][3], r30)
			K[18] = (r33 + D[5][4])
			K[22] = (r14 + D[6][4])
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
			r5 = (K[10] * r8)
			r8 = (K[17] * r6)
			r6 = (r5 * K[29])
			r9 = fma(r8, K[8], r6)
			r6 = (K[7] * r7)
			r7 = (r5 * K[27])
			r10 = fma(K[11], r6, r9)
			r9 = fma(r8, K[13], r7)
			r7 = (r5 * K[12])
			r11 = (0.0 + r10)
			r10 = fma(K[16], r6, r9)
			r9 = (0.0 * r5)
			r5 = fma(r8, K[19], r7)
			r7 = (0.0 + r10)
			r10 = (r11 * K[21])
			r12 = fma(0.0, r8, r9)
			r8 = fma(K[24], r6, r5)
			r5 = (r11 * K[30])
			r9 = fma(r7, K[23], r10)
			r10 = fma(0.0, r6, r12)
			r12 = (0.0 + r8)
			r8 = (r11 * K[25])
			r11 = (r10 + 1.0)
			r10 = fma(r12, K[20], r9)
			r9 = fma(r7, K[9], r5)
			r5 = fma(r7, K[26], r8)
			r8 = fma(K[15], r11, r10)
			r10 = fma(r12, K[28], r9)
			r9 = fma(r12, K[14], r5)
			r12 = (r8 * W[10][1])
			r5 = fma(K[18], r11, r10)
			r10 = (r8 * W[9][1])
			r7 = fma(K[22], r11, r9)
			r9 = (r8 * W[8][1])
			r11 = (r8 * W[11][1])
			r8 = fma(r5, W[10][2], r12)
			r12 = fma(r5, W[9][2], r10)
			r10 = fma(r5, W[8][2], r9)
			r9 = fma(r5, W[11][2], r11)
			r11 = fma(r7, W[10][3], r8)
			r8 = fma(r7, W[9][3], r12)
			r12 = fma(r7, W[8][3], r10)
			r10 = fma(r7, W[11][3], r9)
			r7 = (r11 + W[10][4])
			r11 = (r8 + W[9][4])
			r8 = (r12 + W[8][4])
			r12 = (r10 + W[11][4])
			r2 = r8
			r4 = r11
			r1 = r7
			r3 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

