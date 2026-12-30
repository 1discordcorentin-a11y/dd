-- oink.industries
-- lua source: lua/zarev/vp/za0399/ew0399_muzzle__muzzle_main_copy2.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			K[14] = r13
			if r12 then
				r2 = rsq(r6)
				r5 = r2
			end
			r2 = r5
			if (not r12) then
				r2 = 0
			end
			K[11] = r2
			if r9 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r11 then
				r10 = (r13 * D[8][1])
				K[31] = r10
			else
				K[31] = 0
			end
			if r11 then
				r10 = (r13 * D[9][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r6 = r10
			else
				r6 = 0
			end
			K[9] = r6
			if r12 then
				r6 = (r2 * D[9][2])
				r10 = r6
			else
				r10 = 0
			end
			r6 = (r8 + r7)
			K[19] = r10
			if r11 then
				r11 = (r13 * D[10][1])
				K[14] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[19] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r5 = 0
			end
			K[16] = r5
			if r9 then
				r12 = (r5 * D[8][3])
				K[12] = r12
			else
				K[12] = 0
			end
			if r9 then
				r12 = (r5 * D[9][3])
				K[28] = r12
			else
				K[28] = 0
			end
			if r9 then
				r9 = (r5 * D[10][3])
				K[16] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r11 = (r3 + (-0.40000000596046448))
			r2 = floor(r12)
			r12 = (r4 + r9)
			r13 = (r9 + r5)
			r10 = (r4 + r5)
			r7 = fma(r12, 0.5, (-0.5))
			r12 = fma(r13, 0.5, (-0.5))
			r13 = fma(r10, 0.5, (-0.5))
			r10 = (r9 * 2.0)
			r8 = floor(r10)
			r10 = A.ScaleAttr[2]
			r14 = (r3 + (-0.17000000178813934))
			r15 = (r5 * 2.0)
			r16 = (r2 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = floor(r15)
			r15 = (r2 > 0.0)
			r2 = (r15 and 1.0 or 0.0)
			r15 = (r3 + 0)
			r18 = fma(1.8260869959577035, r14, 0.70999997854232788)
			r19 = fma(0.40000001986821515, r11, 1.1299999952316284)
			r20 = (0.0 - r17)
			r17 = (r20 + r2)
			r20 = fma(1.8260869959577035, r14, 0.70999997854232788)
			r2 = fma(r15, 4.1764704180836283, 0)
			r21 = fma(r15, 4.1764704180836283, 0)
			r22 = fma(r15, 4.1764704180836283, 0)
			r15 = fma(1.8260869959577035, r14, 0.70999997854232788)
			r14 = (r8 < 0.0)
			r23 = (r14 and 1.0 or 0.0)
			r14 = fma(0.40000001986821515, r11, 1.1299999952316284)
			r24 = (r8 > 0.0)
			r8 = (r24 and 1.0 or 0.0)
			r24 = fma(0.40000001986821515, r11, 1.1299999952316284)
			r11 = (r16 < 0.0)
			r25 = (r11 and 1.0 or 0.0)
			r11 = (r16 > 0.0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r23)
			r23 = (r11 + r8)
			r8 = (r3 >= 0)
			r11 = (r8 and 1.0 or 0.0)
			r8 = (r3 >= 0.17000000178813934)
			r26 = (r8 and 1.0 or 0.0)
			r8 = (r7 * 0)
			r7 = (r12 * 0)
			r12 = (r13 * 0)
			r13 = (0.0 - r25)
			r25 = (r13 + r16)
			r16 = fma(r11, 0, 0)
			r13 = fma(r11, 0, 0)
			r27 = fma(r11, 0, 0)
			r28 = (0.0 - r26)
			r29 = fma(r11, r28, r11)
			r28 = fma(r8, 2.0, 0)
			r8 = (r3 >= 0.40000000596046448)
			r11 = (r8 and 1.0 or 0.0)
			r8 = fma(r7, 2.0, 0)
			r7 = fma(r12, 2.0, 0)
			r12 = A.InitRotateAttr[1]
			r30 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r32 = fma(r21, r29, r13)
			r13 = (0.0 - r11)
			r21 = fma(r26, r13, r26)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = fma(r2, r29, r16)
			r16 = fma(r22, r29, r27)
			r27 = (r23 * 0)
			r23 = fma(r20, r21, r32)
			r32 = fma(r18, r21, r26)
			r18 = (0.0 - r3)
			r26 = fma(r11, r18, r11)
			r18 = (r17 * 0)
			r17 = fma(r15, r21, r16)
			r16 = A.ScaleAttr[3]
			r15 = (r28 * r27)
			r21 = (r25 * 0)
			r25 = A.ScaleAttr[4]
			r11 = fma(r24, r26, r32)
			r32 = fma(r14, r26, r23)
			r23 = fma(r19, r26, r17)
			r26 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r19 = A.LocalPosAttr[3]
			r14 = fma(r15, (-2.0), r28)
			r15 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r20 = (r27 * r12)
			r27 = (r1 + D[2][4])
			r29 = (r8 * r21)
			r22 = (r7 * r18)
			r2 = (r18 * r31)
			r18 = (r21 * r30)
			r21 = fma(r20, (-2.0), r12)
			r20 = fma(r29, (-2.0), r8)
			r8 = fma(r22, (-2.0), r7)
			r22 = fma(r2, (-2.0), r31)
			r31 = (r4 + (-0.5))
			r4 = fma(r18, (-2.0), r30)
			r18 = (r5 + (-0.5))
			r5 = (r9 + (-0.5))
			r9 = fma(r3, 1.3700000047683716, r11)
			r11 = fma(r3, 1.3700000047683716, r32)
			r32 = fma(r31, 0, r21)
			r21 = fma(r3, 1.3700000047683716, r23)
			r23 = fma(r18, 0, r22)
			r22 = fma(r5, 6.2831854820251465, r4)
			r4 = ((-0.074000599547213899) * r27)
			r5 = exp2(r4)
			r4 = fma((-19.495720694526682), r5, 19.495720694526682)
			r5 = (0.0 - r4)
			r4 = (r5 + r27)
			r5 = (r4 * 19.999995231629555)
			r4 = (r5 * 0)
			r5 = (r4 * 0)
			r18 = (r4 * (-1))
			r3 = (r4 * 0)
			r4 = ((-0.074000599547213899) * r27)
			r27 = exp2(r4)
			r4 = fma(r27, (-19.999995231629555), 19.999995231629555)
			r27 = fma(r8, r1, r23)
			r8 = fma(r14, r1, r32)
			r14 = fma(r20, r1, r22)
			r20 = (r6 * r9)
			r9 = (r11 * r10)
			r11 = (r21 * r16)
			r21 = fma(r4, r15, r5)
			r5 = fma(r4, r28, r18)
			r18 = sin(r27)
			K[8] = (r20 * D[3][2])
			r20 = cos(r27)
			r27 = cos(r8)
			K[27] = (r9 * D[3][3])
			r9 = sin(r8)
			K[29] = (r11 * D[3][4])
			r11 = sin(r14)
			r8 = fma(r4, r24, r3)
			r3 = cos(r14)
			r14 = fma(r21, r25, r26)
			r26 = fma(r5, r25, r17)
			r17 = fma(r8, r25, r19)
			r25 = (r14 * D[6][1])
			K[17] = (r20 * r27)
			K[13] = (0.0 - r18)
			r8 = (r27 * r11)
			r19 = (r27 * r3)
			r27 = (r9 * r11)
			K[23] = (r20 * r3)
			r5 = (r9 * r3)
			K[18] = (r20 * r9)
			K[20] = (r20 * r11)
			K[21] = fma(r18, r19, r27)
			r11 = (0.0 - r8)
			K[7] = fma(r18, r5, r11)
			r11 = (0.0 - r5)
			K[26] = fma(r18, r8, r11)
			K[10] = fma(r18, r27, r19)
			r18 = (r14 * D[4][1])
			r19 = (r14 * D[5][1])
			r14 = fma(r26, D[4][2], r18)
			r18 = fma(r26, D[6][2], r25)
			r25 = fma(r26, D[5][2], r19)
			r19 = fma(r17, D[4][3], r14)
			r14 = fma(r17, D[5][3], r25)
			K[15] = (r19 + D[4][4])
			r19 = fma(r17, D[6][3], r18)
			K[25] = (r14 + D[5][4])
			K[24] = (r19 + D[6][4])
			K[22] = (0.0 - W[19][3])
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r8)
			r8 = (K[27] * r5)
			r5 = (K[29] * r7)
			r7 = (r8 * K[13])
			r9 = (r8 * K[17])
			r10 = fma(r6, K[23], r7)
			r7 = (r8 * K[18])
			r11 = (0.0 * r8)
			r8 = fma(r6, K[21], r9)
			r9 = fma(K[20], r5, r10)
			r10 = fma(r6, K[7], r7)
			r7 = fma(K[26], r5, r8)
			r8 = (0.0 + r9)
			r9 = fma(0.0, r6, r11)
			r11 = fma(K[10], r5, r10)
			r10 = (0.0 + r7)
			r7 = (r8 * K[31])
			r6 = (r8 * K[30])
			r12 = (0.0 + r11)
			r11 = fma(r10, K[9], r7)
			r7 = fma(0.0, r5, r9)
			r9 = fma(r10, K[19], r6)
			r6 = (r8 * K[14])
			r8 = fma(r12, K[12], r11)
			r11 = (r7 + 1.0)
			r7 = fma(r10, K[11], r6)
			r10 = fma(r12, K[28], r9)
			r9 = fma(K[15], r11, r8)
			r8 = fma(r12, K[16], r7)
			r7 = fma(K[25], r11, r10)
			r10 = (r9 * W[10][1])
			r12 = (r9 * W[9][1])
			r6 = fma(K[24], r11, r8)
			r8 = (r9 * W[11][1])
			r11 = (r9 * W[8][1])
			r9 = fma(r7, W[10][2], r10)
			r10 = fma(r7, W[9][2], r12)
			r12 = fma(r7, W[11][2], r8)
			r8 = fma(r7, W[8][2], r11)
			r11 = fma(r6, W[10][3], r9)
			r9 = fma(r6, W[9][3], r10)
			r10 = fma(r6, W[11][3], r12)
			r12 = fma(r6, W[8][3], r8)
			r8 = (r11 + W[10][4])
			r11 = (r9 + W[9][4])
			r9 = (r10 + W[11][4])
			r10 = (r12 + W[8][4])
			r12 = (r8 + K[22])
			r2 = r10
			r3 = r11
			r1 = r12
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

