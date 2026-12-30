-- oink.industries
-- lua source: lua/zarev/vp/za0053/ew0053_muzzle__ring.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			K[28] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[13] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[18] = r2
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[28] = 0
			end
			if (not r12) then
				K[14] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[21] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[9] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[21] = r2
			end
			if (not r9) then
				K[9] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = (r4 * 2.0)
			r2 = A.RandomAttr[2]
			r13 = floor(r9)
			r9 = A.RandomAttr[3]
			r12 = (r13 < 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (r13 > 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r8 = (r3 + (-0.20000000298023224))
			r5 = fma(r12, 4.8000001192092876, 0.5)
			r10 = fma(r12, 4.8000001192092876, 0.5)
			r7 = fma(r12, 4.8000001192092876, 0.5)
			r12 = (0.0 - r11)
			r11 = (r12 + r13)
			r12 = (r3 + (-0.37999999523162842))
			r13 = (r3 >= 0)
			r6 = (r13 and 1.0 or 0.0)
			r13 = fma(3.6666659767980629, r8, 1.4600000381469727)
			r15 = fma(3.6666659767980629, r8, 1.4600000381469727)
			r16 = fma(3.6666659767980629, r8, 1.4600000381469727)
			r8 = (r9 * 2.0)
			r17 = floor(r8)
			r8 = (r3 >= 0.20000000298023224)
			r18 = (r8 and 1.0 or 0.0)
			r8 = (r2 * 2.0)
			r19 = floor(r8)
			r8 = fma(1.6896550802782015, r12, 2.119999885559082)
			r20 = fma(r6, (-0.5), 0.5)
			r21 = fma(r6, (-0.5), 0.5)
			r22 = fma(r6, (-0.5), 0.5)
			r23 = (r3 + (-0.67000001668930054))
			r24 = (0.0 - r18)
			r25 = fma(r6, r24, r6)
			r24 = fma(1.6896550802782015, r12, 2.119999885559082)
			r6 = fma(1.6896550802782015, r12, 2.119999885559082)
			r12 = (r4 + r9)
			r26 = fma(r23, 1.1818185594784847, 2.6099998950958252)
			r27 = fma(r23, 1.1818185594784847, 2.6099998950958252)
			r28 = fma(r23, 1.1818185594784847, 2.6099998950958252)
			r23 = fma(r5, r25, r20)
			r5 = (r4 + r2)
			r20 = (r17 < 0.0)
			r29 = (r20 and 1.0 or 0.0)
			r20 = (r17 > 0.0)
			r17 = (r20 and 1.0 or 0.0)
			r20 = (r3 >= 0.37999999523162842)
			r30 = (r20 and 1.0 or 0.0)
			r20 = fma(r5, 0.5, (-0.5))
			r5 = (0.0 - r29)
			r29 = (r5 + r17)
			r5 = (r2 + r9)
			r17 = (0.0 - r30)
			r31 = fma(r18, r17, r18)
			r18 = (r20 * 0)
			r20 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = (r19 < 0.0)
			r34 = (r33 and 1.0 or 0.0)
			r33 = fma(r12, 0.5, (-0.5))
			r12 = (r19 > 0.0)
			r19 = (r12 and 1.0 or 0.0)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r10, r25, r21)
			r21 = fma(r7, r25, r22)
			r25 = (r33 * 0)
			r33 = (0.0 - r34)
			r34 = (r33 + r19)
			r33 = (r12 * 0)
			r12 = (r3 >= 0.67000001668930054)
			r19 = (r12 and 1.0 or 0.0)
			r12 = fma(r18, 2.0, 0)
			r18 = (r11 * 0)
			r11 = fma(r13, r31, r23)
			r13 = (r34 * 0)
			r34 = fma(r33, 2.0, 0)
			r33 = fma(r25, 2.0, 0)
			r25 = (0.0 - r19)
			r23 = fma(r30, r25, r30)
			r25 = fma(r15, r31, r5)
			r5 = fma(r16, r31, r21)
			r31 = (r29 * 0)
			r29 = (r12 * r13)
			r16 = (r33 * r18)
			r21 = (r13 * r20)
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = fma(r24, r23, r25)
			r25 = A.ScaleAttr[2]
			r24 = fma(r6, r23, r5)
			r5 = fma(r29, (-2.0), r12)
			r29 = fma(r16, (-2.0), r33)
			r33 = fma(r8, r23, r11)
			r23 = (r34 * r31)
			r8 = fma(r21, (-2.0), r20)
			r20 = (0.0 - r3)
			r21 = fma(r19, r20, r19)
			r19 = (r31 * r17)
			r31 = (r18 * r32)
			r18 = fma(r23, (-2.0), r34)
			r34 = fma(r26, r21, r33)
			r26 = fma(r19, (-2.0), r17)
			r17 = fma(r31, (-2.0), r32)
			r32 = (r9 + (-0.5))
			r9 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r27, r21, r13)
			r27 = A.ScaleAttr[3]
			r13 = fma(r32, 0, r17)
			r32 = A.ScaleAttr[4]
			r17 = fma(r9, 0, r8)
			r9 = fma(r28, r21, r24)
			r28 = fma(r4, 0, r26)
			r4 = fma(r3, 3, r2)
			r2 = (r1 + D[2][4])
			r26 = fma(r29, r1, r13)
			r29 = fma(r5, r1, r17)
			r17 = fma(r3, 3, r34)
			r34 = fma(r18, r1, r28)
			r18 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r5 = fma(r3, 3, r9)
			r9 = (r4 * r25)
			r4 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r13 = (r2 * r2)
			r21 = sin(r26)
			K[26] = (r9 * D[3][3])
			r9 = cos(r29)
			r24 = sin(r29)
			r29 = (r13 * 0)
			r13 = cos(r26)
			r26 = (r14 * r17)
			r14 = cos(r34)
			r17 = sin(r34)
			r34 = (r5 * r27)
			r5 = (r29 * 0.5)
			r27 = (r5 * (-1))
			r5 = (r29 * 0.5)
			r8 = (r5 * 0)
			K[25] = (r26 * D[3][2])
			r26 = (r29 * 0.5)
			r29 = (r26 * 0)
			r26 = fma(r2, r18, r29)
			K[30] = (r34 * D[3][4])
			K[8] = (r13 * r14)
			K[29] = (0.0 - r21)
			K[27] = (r13 * r9)
			r34 = (r9 * r14)
			r18 = (r24 * r17)
			r29 = (r9 * r17)
			r9 = (r24 * r14)
			K[11] = fma(r21, r34, r18)
			K[10] = (r13 * r17)
			K[15] = (r13 * r24)
			r13 = fma(r2, r28, r27)
			r27 = (0.0 - r9)
			K[12] = fma(r21, r29, r27)
			r27 = fma(r26, r32, r4)
			r26 = (0.0 - r29)
			K[20] = fma(r21, r9, r26)
			r26 = fma(r2, r1, r8)
			r2 = fma(r13, r32, r25)
			K[24] = fma(r21, r18, r34)
			r21 = (r27 * D[4][1])
			r34 = (r27 * D[6][1])
			r18 = fma(r26, r32, r3)
			r3 = (r27 * D[5][1])
			r27 = fma(r2, D[4][2], r21)
			r21 = fma(r2, D[6][2], r34)
			r34 = fma(r2, D[5][2], r3)
			r3 = fma(r18, D[4][3], r27)
			r27 = fma(r18, D[5][3], r34)
			K[16] = (r3 + D[4][4])
			r3 = fma(r18, D[6][3], r21)
			K[19] = (r27 + D[5][4])
			K[23] = (r3 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r8)
			r8 = (K[25] * r6)
			r6 = (r5 * K[29])
			r9 = (K[30] * r7)
			r7 = fma(r8, K[8], r6)
			r6 = (r5 * K[27])
			r10 = fma(r8, K[11], r6)
			r6 = fma(r9, K[10], r7)
			r7 = (r5 * K[15])
			r11 = fma(K[12], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[20], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[22])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[24], r9, r5)
			r5 = fma(r7, K[14], r11)
			r11 = (r10 * K[17])
			r8 = (0.0 + r6)
			r6 = fma(0.0, r9, r12)
			r12 = (r10 * K[13])
			r10 = fma(r7, K[28], r11)
			r11 = fma(r8, K[9], r5)
			r5 = (r6 + 1.0)
			r6 = fma(r7, K[18], r12)
			r12 = fma(r8, K[7], r10)
			r10 = fma(K[16], r5, r11)
			r11 = fma(r8, K[21], r6)
			r6 = fma(K[19], r5, r12)
			r12 = (r10 * W[0][1])
			r8 = (r10 * W[1][1])
			r7 = fma(K[23], r5, r11)
			r5 = (r10 * W[2][1])
			r11 = (r10 * W[9][1])
			r9 = (r10 * W[8][1])
			r13 = fma(r6, W[0][2], r12)
			r12 = fma(r6, W[1][2], r8)
			r8 = (r10 * W[3][1])
			r14 = fma(r6, W[2][2], r5)
			r5 = fma(r6, W[9][2], r11)
			r11 = fma(r6, W[8][2], r9)
			r9 = fma(r7, W[0][3], r13)
			r13 = fma(r7, W[1][3], r12)
			r12 = fma(r6, W[3][2], r8)
			r8 = fma(r7, W[2][3], r14)
			r14 = fma(r7, W[9][3], r5)
			r5 = fma(r7, W[8][3], r11)
			r11 = (r9 + W[0][4])
			r9 = (r13 + W[1][4])
			r13 = fma(r7, W[3][3], r12)
			r12 = (r8 + W[2][4])
			r8 = (r14 + W[9][4])
			r14 = (r5 + W[8][4])
			r5 = (r11 * W[7][1])
			r15 = (r11 * W[6][1])
			r11 = (r13 + W[3][4])
			r13 = (r12 + 0.20000000298023224)
			r12 = fma(r9, W[7][2], r5)
			r5 = fma(r9, W[6][2], r15)
			r9 = (r10 * W[11][1])
			r10 = fma(r13, W[7][3], r12)
			r12 = fma(r13, W[6][3], r5)
			r5 = fma(r6, W[11][2], r9)
			r6 = fma(r11, W[7][4], r10)
			r10 = fma(r11, W[6][4], r12)
			r12 = (1.0 / r6)
			r6 = fma(r7, W[11][3], r5)
			r5 = (r6 + W[11][4])
			r6 = (r10 * r12)
			r12 = (r6 * r5)
			r3 = r14
			r4 = r8
			r1 = r12
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

