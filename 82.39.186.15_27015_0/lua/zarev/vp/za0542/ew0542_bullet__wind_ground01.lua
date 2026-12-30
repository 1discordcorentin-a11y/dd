-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_bullet__wind_ground01.lua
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
			K[14] = r5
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
			K[11] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[29] = r10
			else
				K[29] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[28] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[14] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[28] = 0
			end
			if (not r12) then
				K[8] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[15] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[12] = r12
			else
				K[12] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[15] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = (r4 * 2.0)
			r12 = (r9 * 2.0)
			r11 = floor(r6)
			r6 = floor(r12)
			r12 = A.RandomAttr[3]
			r2 = (r11 < 0.0)
			r5 = (r2 and 1.0 or 0.0)
			r2 = (r11 > 0.0)
			r11 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0.5)
			r7 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r5)
			r5 = (r2 + r11)
			r2 = (r3 + 0)
			r11 = (r3 + (-0.17000000178813934))
			r8 = (r12 * 2.0)
			r14 = (r3 + (-0.5))
			r15 = floor(r8)
			r8 = fma(r2, 2.3529410553019781, 0.11999999731779099)
			r16 = fma(r2, 0.82352966957026019, 0.52999997138977051)
			r17 = fma(r2, 2.3529410553019781, 0.11999999731779099)
			r2 = fma(1.030303137033111, r11, 0.51999998092651367)
			r18 = (r6 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(0.57575757165257269, r11, 0.67000001668930054)
			r20 = (r6 > 0.0)
			r6 = (r20 and 1.0 or 0.0)
			r20 = fma(1.030303137033111, r11, 0.51999998092651367)
			r11 = fma(r14, 0.27999997138977051, 0.86000001430511475)
			r21 = fma(r14, 0.27999997138977051, 0.86000001430511475)
			r22 = (r15 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(r14, 0.27999997138977051, 0.86000001430511475)
			r14 = (r3 >= 0.17000000178813934)
			r24 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r19)
			r19 = (r14 + r6)
			r6 = (r15 > 0.0)
			r15 = (r6 and 1.0 or 0.0)
			r6 = fma(r10, (-0.11999999731779099), 0.11999999731779099)
			r14 = fma(r10, (-0.52999997138977051), 0.52999997138977051)
			r25 = fma(r10, (-0.11999999731779099), 0.11999999731779099)
			r26 = (0.0 - r24)
			r27 = fma(r10, r26, r10)
			r10 = (0.0 - r23)
			r23 = (r10 + r15)
			r15 = (r4 + r9)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = (r4 + r12)
			r26 = fma(r8, r27, r6)
			r6 = (r9 + r12)
			r8 = (r1 * (-0.074000599547213899))
			r28 = fma(r15, 0.5, (-0.5))
			r15 = fma(r10, 0.5, (-0.5))
			r10 = (r19 * 0)
			r19 = fma(r6, 0.5, (-0.5))
			r6 = (r28 * 0)
			r28 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = (0.0 - r7)
			r32 = fma(r24, r31, r24)
			r24 = exp2(r8)
			r8 = (r15 * 0)
			r15 = fma(r16, r27, r14)
			r16 = fma(r17, r27, r25)
			r17 = A.ScaleAttr[3]
			r27 = (r23 * 0)
			r23 = fma(r6, 2.0, 0)
			r6 = (r5 * 0)
			r5 = fma(r8, 2.0, 0)
			r8 = fma(r2, r32, r26)
			r26 = (r23 * r10)
			r2 = (0.0 - r3)
			r25 = fma(r7, r2, r7)
			r7 = fma(r18, r32, r15)
			r18 = fma(r20, r32, r16)
			r20 = (r5 * r6)
			r32 = (r19 * 0)
			r19 = fma(r21, r25, r8)
			r21 = fma(r11, r25, r7)
			r11 = fma(r26, (-2.0), r23)
			r23 = fma(r20, (-2.0), r5)
			r5 = fma(r32, 2.0, 0)
			r32 = (r10 * r28)
			r10 = (r27 * r29)
			r20 = (r6 * r30)
			r6 = fma(r24, (-19.999995231629555), 19.999995231629555)
			r24 = (r5 * r27)
			r27 = fma(r32, (-2.0), r28)
			r32 = (r4 + (-0.5))
			r4 = fma(r10, (-2.0), r29)
			r10 = A.ScaleAttr[2]
			r29 = fma(r20, (-2.0), r30)
			r30 = (r12 + (-0.5))
			r12 = fma(r32, 0.034906584769487381, r27)
			r27 = (r9 + (-0.5))
			r9 = fma(r22, r25, r18)
			r25 = (r1 + D[2][4])
			r1 = fma(r30, 0, r29)
			r29 = fma(r24, (-2.0), r5)
			r24 = fma(r27, 6.2831854820251465, r4)
			r4 = A.ScaleAttr[4]
			r27 = fma(r11, r6, r12)
			r12 = fma(r3, 1, r19)
			r19 = fma(r3, 1, r21)
			r21 = fma(r23, r6, r1)
			r1 = fma(r3, 1, r9)
			r9 = fma(r29, r6, r24)
			r24 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r3 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r5 = sin(r27)
			r30 = cos(r27)
			r27 = cos(r21)
			r22 = sin(r21)
			r21 = (r19 * r10)
			K[19] = sin(r9)
			r19 = cos(r9)
			r9 = (r13 * r12)
			r12 = (r1 * r17)
			K[24] = (r21 * D[3][3])
			K[25] = (r9 * D[3][2])
			r9 = (r5 * r27)
			r21 = (r22 * r30)
			r1 = (r5 * r22)
			r17 = (r30 * r27)
			r13 = (0.0 - r21)
			K[9] = fma(K[19], r9, r13)
			r13 = (r25 * (-0.10469736757103847))
			r10 = exp2(r13)
			r13 = fma((-13.779668519565341), r10, 13.779668519565341)
			r10 = (0.0 - r13)
			r13 = (r25 + r10)
			r10 = (r13 * 14.285715745420021)
			r13 = (r10 * 0)
			r10 = (r13 * 0)
			r18 = (r13 * 0)
			r32 = (r13 * 1)
			r13 = (r25 * (-0.10469736757103847))
			r25 = exp2(r13)
			r13 = fma(r25, (-14.285715745420021), 14.285715745420021)
			K[10] = (r12 * D[3][4])
			K[16] = (r27 * r19)
			K[17] = fma(K[19], r1, r17)
			K[18] = fma(K[19], r17, r1)
			K[13] = (r22 * r19)
			r22 = fma(r13, r23, r18)
			K[22] = (r5 * r19)
			r5 = fma(r13, r3, r10)
			r10 = fma(r13, r11, r32)
			r11 = (0.0 - r9)
			K[20] = fma(K[19], r21, r11)
			r21 = fma(r5, r4, r24)
			K[7] = (r30 * r19)
			r30 = fma(r22, r4, r6)
			r22 = (r21 * D[4][1])
			r6 = fma(r10, r4, r29)
			r4 = (r21 * D[6][1])
			r10 = fma(r30, D[4][2], r22)
			r22 = (r21 * D[5][1])
			r21 = fma(r30, D[6][2], r4)
			r4 = fma(r6, D[4][3], r10)
			r10 = fma(r30, D[5][2], r22)
			K[26] = (r4 + D[4][4])
			r4 = fma(r6, D[5][3], r10)
			r10 = fma(r6, D[6][3], r21)
			K[23] = (r4 + D[5][4])
			K[21] = (r10 + D[6][4])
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
			r5 = fma(0.5, (-0.10000000149011612), r6)
			r6 = (K[24] * r5)
			r5 = (K[25] * r8)
			r8 = (r6 * K[9])
			r9 = (K[10] * r7)
			r7 = (r6 * K[17])
			r10 = fma(r5, K[16], r8)
			r8 = fma(r5, K[13], r7)
			r7 = fma(K[18], r9, r10)
			r10 = (r6 * K[22])
			r11 = fma(K[20], r9, r8)
			r8 = (0.0 + r7)
			r7 = (0.0 - r5)
			r12 = fma(K[19], r7, r10)
			r10 = (0.0 * r6)
			r6 = (0.0 + r11)
			r11 = (r8 * K[30])
			r7 = fma(K[7], r9, r12)
			r12 = fma(0.0, r5, r10)
			r5 = fma(r6, K[8], r11)
			r11 = (r8 * K[29])
			r10 = (0.0 + r7)
			r7 = fma(0.0, r9, r12)
			r12 = (r8 * K[14])
			r8 = fma(r6, K[28], r11)
			r11 = fma(r10, K[12], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r6, K[11], r12)
			r6 = fma(r10, K[27], r8)
			r8 = fma(K[26], r5, r11)
			r11 = fma(r10, K[15], r7)
			r10 = (r8 * W[11][1])
			r7 = (r8 * W[10][1])
			r12 = (r8 * W[9][1])
			r9 = fma(K[23], r5, r6)
			r6 = (r8 * W[8][1])
			r8 = fma(K[21], r5, r11)
			r5 = fma(r9, W[11][2], r10)
			r10 = fma(r9, W[10][2], r7)
			r7 = fma(r9, W[9][2], r12)
			r12 = fma(r9, W[8][2], r6)
			r9 = fma(r8, W[11][3], r5)
			r5 = fma(r8, W[10][3], r10)
			r10 = fma(r8, W[9][3], r7)
			r7 = fma(r8, W[8][3], r12)
			r12 = (r9 + W[11][4])
			r9 = (r5 + W[10][4])
			r5 = (r10 + W[9][4])
			r10 = (r7 + W[8][4])
			r2 = r10
			r3 = r5
			r1 = r9
			r4 = r12
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

