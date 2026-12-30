-- oink.industries
-- lua source: lua/zarev/vp/za0141/ew0141_bullet__splash_2_r.lua
local H = ...
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r4 = A.LocalVecAttr[3]
			r5 = (r1 + D[2][4])
			r6 = A.EmtMat2Attr[1]
			r7 = A.EmtMat2Attr[2]
			r8 = A.EmtMat2Attr[3]
			r9 = (r1 < 0.0010000000474974513)
			r10 = A.EmtMat0Attr[1]
			r11 = A.EmtMat0Attr[2]
			r12 = A.EmtMat0Attr[3]
			r13 = A.EmtMat1Attr[1]
			r14 = A.EmtMat1Attr[2]
			r15 = A.EmtMat1Attr[3]
			r16 = ((-0.18442457895482067) * r5)
			r17 = exp2(r16)
			r16 = fma((-7.8226830077428211), r17, 7.8226830077428211)
			r17 = (0.0 - r16)
			r16 = (r17 + r5)
			r17 = (r16 * 8.3333330021964311)
			r16 = (r17 * 9.9999997473787516e-05)
			r17 = (r16 * 0)
			r18 = (r16 * 0)
			r19 = (r16 * 0)
			r16 = ((-0.18442457895482067) * r5)
			r5 = exp2(r16)
			r16 = fma(r5, (-8.3333330021964311), 8.3333330021964311)
			r5 = fma(r16, r2, r17)
			r17 = fma(r16, r3, r18)
			r18 = fma(r16, r4, r19)
			r16 = (r1 * (-0.18442457895482067))
			r19 = exp2(r16)
			r16 = fma((-7.8226830077428211), r19, 7.8226830077428211)
			r19 = (0.0 - r16)
			r16 = (r1 + r19)
			r19 = (r16 * 8.3333330021964311)
			r16 = (r19 * 9.9999997473787516e-05)
			r19 = (r16 * 0)
			r20 = (r16 * 0)
			r21 = (r16 * 0)
			r16 = (r1 * (-0.18442457895482067))
			r1 = exp2(r16)
			r16 = fma(r1, (-8.3333330021964311), 8.3333330021964311)
			r1 = fma(r16, r3, r20)
			r20 = fma(r16, r4, r21)
			r21 = fma(r16, r2, r19)
			r16 = r21
			r21 = r1
			r1 = r20
			if r9 then
				r9 = (r2 * r2)
				r20 = fma(r3, r3, r9)
				r9 = fma(r4, r4, r20)
				r20 = rsq(r9)
				r9 = (r20 * r2)
				r2 = (r20 * r3)
				r3 = (r20 * r4)
				r4 = fma(r9, (-0.0010000000474974513), r5)
				r9 = fma(r2, (-0.0010000000474974513), r17)
				r2 = fma(r3, (-0.0010000000474974513), r18)
				r16 = r4
				r21 = r9
				r1 = r2
			end
			r2 = (0.0 - r16)
			r16 = (r5 + r2)
			r2 = (0.0 - r21)
			r21 = (r17 + r2)
			r2 = (0.0 - r1)
			r1 = (r18 + r2)
			r2 = (r16 * r10)
			r9 = (r16 * r13)
			r4 = (r16 * r6)
			r16 = fma(r21, r11, r2)
			r2 = fma(r21, r14, r9)
			r9 = fma(r21, r7, r4)
			r21 = fma(r1, r12, r16)
			r16 = fma(r1, r15, r2)
			r2 = fma(r1, r8, r9)
			r1 = (0.0 + r21)
			r21 = (0.0 + r16)
			r16 = (0.0 + r2)
			r2 = (r1 * r1)
			r9 = fma(r21, r21, r2)
			r2 = fma(r16, r16, r9)
			r9 = sqrt(r2)
			r2 = (r9 < 0.0010000000474974513)
			r9 = r1
			r1 = r21
			r21 = r16
			if r2 then
				r2 = (r5 * r6)
				r16 = (r5 * r13)
				r4 = (r5 * r10)
				r3 = fma(r17, r7, r2)
				r2 = fma(r17, r14, r16)
				r16 = fma(r17, r11, r4)
				r4 = fma(r18, r8, r3)
				r3 = fma(r18, r15, r2)
				r2 = fma(r18, r12, r16)
				r16 = (0.0 + r4)
				r4 = (0.0 + r3)
				r3 = (0.0 + r2)
				r9 = r3
				r1 = r4
				r21 = r16
			end
			r16 = (r9 * r9)
			r4 = A.ScaleAttr[1]
			r3 = A.ScaleAttr[2]
			r2 = A.ScaleAttr[3]
			r20 = A.ScaleAttr[4]
			r19 = fma(r1, r1, r16)
			r16 = A.RandomAttr[1]
			r22 = fma(r21, r21, r19)
			r19 = rsq(r22)
			K[19] = (r19 * r1)
			r1 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			K[11] = (r19 * r21)
			K[17] = (r19 * r9)
			r19 = mn(0.0, r16)
			r16 = (0.0 - W[16][3])
			r9 = (K[19] * r16)
			r16 = (0.0 - W[16][1])
			r21 = (K[11] * r16)
			r16 = (0.0 - W[16][2])
			r24 = (K[17] * r16)
			r16 = (r19 + (-0.0))
			r19 = clamp(r16, 0.0, 1.0)
			r16 = (0.0 - W[16][2])
			r25 = (0.0 - r9)
			r9 = fma(K[11], r16, r25)
			r25 = (r3 * 1)
			r3 = (0.0 - W[16][3])
			r16 = (0.0 - r21)
			r21 = fma(K[17], r3, r16)
			r16 = (0.0 - W[16][1])
			r3 = (0.0 - r24)
			r24 = fma(K[19], r16, r3)
			r3 = (r19 + r4)
			r19 = (r9 * r9)
			K[14] = (r25 * D[3][3])
			r25 = (r2 * 1)
			r2 = (r3 * 1)
			r3 = fma(r21, r21, r19)
			r19 = fma(r5, r20, r1)
			r1 = A.EmtMat0Attr[4]
			r5 = fma(r17, r20, r22)
			r17 = A.EmtMat1Attr[4]
			r22 = fma(r24, r24, r3)
			r3 = (r19 * r10)
			r10 = rsq(r22)
			r22 = (r19 * r13)
			K[12] = (r2 * D[3][2])
			r2 = (r19 * r6)
			r19 = fma(r18, r20, r23)
			r23 = fma(r5, r11, r3)
			r3 = fma(r5, r14, r22)
			r14 = fma(r5, r7, r2)
			r7 = A.EmtMat2Attr[4]
			K[21] = (r25 * D[3][4])
			r25 = fma(r19, r12, r23)
			K[7] = (r24 * r10)
			K[8] = (r9 * r10)
			K[9] = (r21 * r10)
			r21 = fma(r19, r15, r3)
			r15 = (K[19] * K[7])
			r3 = (K[11] * K[8])
			K[16] = (r25 + r1)
			r1 = fma(r19, r8, r14)
			r14 = (0.0 - r15)
			K[15] = fma(K[11], K[9], r14)
			r14 = (K[17] * K[9])
			r15 = (0.0 - r3)
			K[13] = fma(K[17], K[7], r15)
			K[10] = (r21 + r17)
			r21 = (0.0 - r14)
			K[18] = fma(K[19], K[8], r21)
			K[20] = (r1 + r7)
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r5)
			r5 = (K[17] * r6)
			r9 = (K[12] * r8)
			r8 = (K[21] * r7)
			r7 = (K[19] * r6)
			r10 = fma(K[8], r9, r5)
			r5 = fma(K[9], r9, r7)
			r7 = (K[11] * r6)
			r6 = fma(K[15], r8, r10)
			r10 = fma(K[7], r9, r7)
			r9 = fma(K[13], r8, r5)
			r5 = (r6 + K[16])
			r6 = fma(K[18], r8, r10)
			r8 = (r9 + K[10])
			r9 = (0.0 + r5)
			r5 = (r6 + K[20])
			r6 = (0.0 + r8)
			r8 = (r9 * W[0][1])
			r10 = (r9 * W[1][1])
			r7 = (0.0 + r5)
			r5 = (r9 * W[2][1])
			r11 = (r9 * W[9][1])
			r12 = fma(r6, W[0][2], r8)
			r8 = fma(r6, W[1][2], r10)
			r10 = (r9 * W[3][1])
			r13 = fma(r6, W[2][2], r5)
			r5 = fma(r6, W[9][2], r11)
			r11 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r8)
			r8 = fma(r6, W[3][2], r10)
			r10 = fma(r7, W[2][3], r13)
			r13 = fma(r7, W[9][3], r5)
			r5 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = fma(r7, W[3][3], r8)
			r8 = (r10 + W[2][4])
			r10 = (r13 + W[9][4])
			r13 = (r5 * W[7][1])
			r14 = (r5 * W[6][1])
			r5 = (r12 + W[3][4])
			r12 = (r8 + (-0.05000000074505806))
			r8 = fma(r11, W[7][2], r13)
			r13 = fma(r11, W[6][2], r14)
			r11 = fma(r12, W[7][3], r8)
			r8 = (r9 * W[11][1])
			r14 = (r9 * W[8][1])
			r9 = fma(r12, W[6][3], r13)
			r13 = fma(r5, W[7][4], r11)
			r11 = fma(r6, W[11][2], r8)
			r8 = (1.0 / r13)
			r13 = fma(r6, W[8][2], r14)
			r14 = fma(r5, W[6][4], r9)
			r5 = fma(r7, W[11][3], r11)
			r11 = fma(r7, W[8][3], r13)
			r7 = (r5 + W[11][4])
			r5 = (r14 * r8)
			r8 = (r11 + W[8][4])
			r11 = (r5 * r7)
			r2 = r8
			r4 = r10
			r1 = r11
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

